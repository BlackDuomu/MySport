// manager/WorkoutManager.ets
import { WorkoutData } from '../model/WorkoutData';
import { SensorService } from '../services/SensorService';
import { HeartService } from '../services/HeartService';
import { LocationService } from '../services/LocationService';

export class WorkoutManager {
  private static instance: WorkoutManager;
  public workoutData: WorkoutData = new WorkoutData();

  private timer: number = -1;
  private isRunning: boolean = false;

  // 使用依赖注入或直接引用
  private sensorService = new SensorService();
  private heartService = new HeartService();
  private locationService = new LocationService();

  public static getInstance(): WorkoutManager {
    if (!WorkoutManager.instance) {
      WorkoutManager.instance = new WorkoutManager();
    }
    return WorkoutManager.instance;
  }

  public start(): void {
    if (this.isRunning) return;
    this.isRunning = true;

    this.timer = setInterval(() => {
      this.workoutData.time++;
      this.calculateCalories();
    }, 1000);

    this.sensorService.startPedometer((steps) => {
      this.workoutData.steps = steps;
    });

    this.heartService.start((rate) => {
      this.workoutData.heartRate = rate;
    });

    this.locationService.start((dist) => {
      this.workoutData.distance = dist;
    });
  }

  public stop(): void {
    clearInterval(this.timer);
    this.sensorService.stopPedometer();
    this.heartService.stop();
    this.locationService.stop();
    this.isRunning = false;
  }

  private calculateCalories(): void {
    const met = 7;
    const weight = 70;
    // 逻辑计算
    this.workoutData.calories = Math.floor(met * weight * (this.workoutData.time / 3600));
  }
}