// manager/WorkoutManager.ets
import { WorkoutData } from '../model/WorkoutData';
import { SensorService } from '../services/SensorService';
import { HeartService } from '../services/HeartService';
import { LocationService } from '../services/LocationService';
import { WorkoutSample } from '../model/WorkoutSample';
import { WorkoutSession, WorkoutSessionListItem } from '../model/WorkoutSession';
import { WorkoutRecordRepository } from '../services/WorkoutRecordRepository';
import { SyncResult, WorkoutSyncService } from '../services/WorkoutSyncService';

export class WorkoutManager {
  private static instance: WorkoutManager;
  public workoutData: WorkoutData = new WorkoutData();

  private timer: number = -1;
  private isRunning: boolean = false;

  private readonly sensorService = new SensorService();
  private readonly heartService = new HeartService();
  private readonly locationService = new LocationService();
  private readonly repository = WorkoutRecordRepository.getInstance();
  private readonly syncService = WorkoutSyncService.getInstance();

  private currentSessionId: string = '';
  private sessionStartTimestamp: number = 0;
  private samples: WorkoutSample[] = [];
  private lastSavedSessionId: string = '';

  public static getInstance(): WorkoutManager {
    if (!WorkoutManager.instance) {
      WorkoutManager.instance = new WorkoutManager();
    }
    return WorkoutManager.instance;
  }

  public start(): void {
    if (this.isRunning) {
      return;
    }

    if (!this.currentSessionId) {
      this.initializeNewSession();
    }

    this.isRunning = true;
    this.startServices();

    this.timer = setInterval(() => {
      this.workoutData.time++;
      this.workoutData.distance = this.locationService.getDistance();
      this.calculateCalories();
      this.appendSample();
    }, 1000);
  }

  public pause(): void {
    if (!this.isRunning) {
      return;
    }
    this.stopServices();
    this.isRunning = false;
  }

  public async finish(): Promise<WorkoutSession | null> {
    if (!this.currentSessionId) {
      return null;
    }

    this.pause();

    const session: WorkoutSession = {
      sessionId: this.currentSessionId,
      deviceType: (AppStorage.get('deviceType') as string) || 'unknown',
      startTimestamp: this.sessionStartTimestamp,
      endTimestamp: Date.now(),
      samples: [...this.samples],
      summary: {
        time: this.workoutData.time,
        steps: this.workoutData.steps,
        heartRate: this.workoutData.heartRate,
        distance: this.workoutData.distance,
        calories: this.workoutData.calories
      }
    };

    this.lastSavedSessionId = await this.repository.saveSession(session);
    this.currentSessionId = '';
    this.sessionStartTimestamp = 0;
    this.samples = [];

    return session;
  }

  public async stop(): Promise<void> {
    await this.finish();
  }

  public getLastSavedSessionId(): string {
    return this.lastSavedSessionId;
  }

  public async listSessions(limit: number = 50): Promise<WorkoutSessionListItem[]> {
    return this.repository.listSessionSummaries(limit);
  }

  public async exportSession(sessionId: string): Promise<string> {
    return this.repository.exportSessionToFile(sessionId);
  }

  public async relaySessionToPhone(sessionId: string): Promise<SyncResult> {
    const session = await this.repository.getSessionById(sessionId);
    if (!session) {
      return {
        success: false,
        statusCode: 404,
        message: `session not found: ${sessionId}`
      };
    }

    return this.syncService.publishSessionToPhone(session);
  }

  public async pullSessionsFromWatch(): Promise<number> {
    const sessions = await this.syncService.pullSessionsFromWatch();
    for (const session of sessions) {
      await this.repository.saveSession(session);
    }
    return sessions.length;
  }

  // Keep backward compatibility for existing callers.
  public async resendSession(sessionId: string, _endpoint: string): Promise<SyncResult> {
    return this.relaySessionToPhone(sessionId);
  }

  private initializeNewSession(): void {
    this.workoutData.reset();
    this.currentSessionId = `${Date.now()}`;
    this.sessionStartTimestamp = Date.now();
    this.samples = [];
  }

  private startServices(): void {
    this.sensorService.startPedometer((steps) => {
      this.workoutData.steps = steps;
    });

    this.heartService.start((rate) => {
      this.workoutData.heartRate = rate;
    });

    this.locationService.start((_lat, _lon) => {
      this.workoutData.distance = this.locationService.getDistance();
    });
  }

  private stopServices(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
      this.timer = -1;
    }
    this.sensorService.stopPedometer();
    this.heartService.stop();
    this.locationService.stop();
  }

  private appendSample(): void {
    this.samples.push({
      timestamp: Date.now(),
      elapsedSeconds: this.workoutData.time,
      steps: this.workoutData.steps,
      heartRate: this.workoutData.heartRate,
      distance: this.workoutData.distance,
      calories: this.workoutData.calories
    });
  }

  private calculateCalories(): void {
    const met = 7;
    const weight = 70;
    this.workoutData.calories = Math.floor(met * weight * (this.workoutData.time / 3600));
  }
}