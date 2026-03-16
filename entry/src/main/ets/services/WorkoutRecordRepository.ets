import { relationalStore } from '@kit.ArkData';
import common from '@ohos.app.ability.common';
import { WorkoutSession } from '../model/WorkoutSession';

export class WorkoutRecordRepository {
  private static instance: WorkoutRecordRepository;
  private store: relationalStore.RdbStore | null = null;
  private initPromise: Promise<void> | null = null;
  private latestSessionId: string = '';

  static getInstance(): WorkoutRecordRepository {
    if (!WorkoutRecordRepository.instance) {
      WorkoutRecordRepository.instance = new WorkoutRecordRepository();
    }
    return WorkoutRecordRepository.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.store || this.initPromise) {
      if (this.initPromise) {
        await this.initPromise;
      }
      return;
    }

    this.initPromise = (async () => {
      const config: relationalStore.StoreConfig = {
        name: 'workout.db',
        securityLevel: relationalStore.SecurityLevel.S1
      };

      this.store = await relationalStore.getRdbStore(context, config);
      await this.createTables();
    })();

    try {
      await this.initPromise;
    } finally {
      this.initPromise = null;
    }
  }

  async saveSession(session: WorkoutSession): Promise<string> {
    if (this.initPromise) {
      await this.initPromise;
    }

    if (!this.store) {
      throw new Error('WorkoutRecordRepository is not initialized.');
    }

    await this.store.executeSql('BEGIN TRANSACTION');
    try {
      await this.store.executeSql(
        `INSERT OR REPLACE INTO workout_session(
          session_id, device_type, start_ts, end_ts, time, steps, heart_rate, distance, calories, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          session.sessionId,
          session.deviceType,
          session.startTimestamp,
          session.endTimestamp,
          session.summary.time,
          session.summary.steps,
          session.summary.heartRate,
          session.summary.distance,
          session.summary.calories,
          Date.now()
        ]
      );

      await this.store.executeSql('DELETE FROM workout_sample WHERE session_id = ?', [session.sessionId]);

      for (const sample of session.samples) {
        await this.store.executeSql(
          `INSERT INTO workout_sample(
            session_id, ts, elapsed_seconds, steps, heart_rate, distance, calories
          ) VALUES (?, ?, ?, ?, ?, ?, ?)`,
          [
            session.sessionId,
            sample.timestamp,
            sample.elapsedSeconds,
            sample.steps,
            sample.heartRate,
            sample.distance,
            sample.calories
          ]
        );
      }

      await this.store.executeSql('COMMIT');
    } catch (err) {
      await this.store.executeSql('ROLLBACK');
      if (err instanceof Error) {
        throw err;
      }
      throw new Error(String(err));
    }

    this.latestSessionId = session.sessionId;
    return session.sessionId;
  }

  getLatestSessionId(): string {
    return this.latestSessionId;
  }

  private async createTables(): Promise<void> {
    if (!this.store) {
      return;
    }

    await this.store.executeSql(
      `CREATE TABLE IF NOT EXISTS workout_session (
        session_id TEXT PRIMARY KEY,
        device_type TEXT,
        start_ts INTEGER,
        end_ts INTEGER,
        time INTEGER,
        steps INTEGER,
        heart_rate INTEGER,
        distance REAL,
        calories INTEGER,
        created_at INTEGER
      )`
    );

    await this.store.executeSql(
      `CREATE TABLE IF NOT EXISTS workout_sample (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id TEXT,
        ts INTEGER,
        elapsed_seconds INTEGER,
        steps INTEGER,
        heart_rate INTEGER,
        distance REAL,
        calories INTEGER
      )`
    );

    await this.store.executeSql(
      'CREATE INDEX IF NOT EXISTS idx_workout_sample_session_id ON workout_sample(session_id)'
    );
  }
}
