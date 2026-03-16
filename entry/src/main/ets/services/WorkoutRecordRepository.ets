import { relationalStore } from '@kit.ArkData';
import fs from '@ohos.file.fs';
import common from '@ohos.app.ability.common';
import { WorkoutSession, WorkoutSessionListItem } from '../model/WorkoutSession';
import { WorkoutSample } from '../model/WorkoutSample';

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

  async listSessionSummaries(limit: number = 50): Promise<WorkoutSessionListItem[]> {
    if (this.initPromise) {
      await this.initPromise;
    }
    if (!this.store) {
      throw new Error('WorkoutRecordRepository is not initialized.');
    }

    const rows: WorkoutSessionListItem[] = [];
    const sql = `SELECT session_id, device_type, start_ts, end_ts, time, steps, heart_rate, distance, calories
      FROM workout_session ORDER BY start_ts DESC LIMIT ?`;
    const resultSet = await this.store.querySql(sql, [limit]);

    try {
      let hasRow = resultSet.goToFirstRow();
      while (hasRow) {
        rows.push({
          sessionId: resultSet.getString(0),
          deviceType: resultSet.getString(1),
          startTimestamp: Number(resultSet.getLong(2)),
          endTimestamp: Number(resultSet.getLong(3)),
          time: Number(resultSet.getLong(4)),
          steps: Number(resultSet.getLong(5)),
          heartRate: Number(resultSet.getLong(6)),
          distance: resultSet.getDouble(7),
          calories: Number(resultSet.getLong(8))
        });
        hasRow = resultSet.goToNextRow();
      }
    } finally {
      resultSet.close();
    }

    return rows;
  }

  async getSessionById(sessionId: string): Promise<WorkoutSession | null> {
    if (this.initPromise) {
      await this.initPromise;
    }
    if (!this.store) {
      throw new Error('WorkoutRecordRepository is not initialized.');
    }

    const sessionSql = `SELECT session_id, device_type, start_ts, end_ts, time, steps, heart_rate, distance, calories
      FROM workout_session WHERE session_id = ? LIMIT 1`;
    const sessionRs = await this.store.querySql(sessionSql, [sessionId]);

    try {
      if (!sessionRs.goToFirstRow()) {
        return null;
      }

      const session: WorkoutSession = {
        sessionId: sessionRs.getString(0),
        deviceType: sessionRs.getString(1),
        startTimestamp: Number(sessionRs.getLong(2)),
        endTimestamp: Number(sessionRs.getLong(3)),
        samples: await this.getSamplesBySessionId(sessionId),
        summary: {
          time: Number(sessionRs.getLong(4)),
          steps: Number(sessionRs.getLong(5)),
          heartRate: Number(sessionRs.getLong(6)),
          distance: sessionRs.getDouble(7),
          calories: Number(sessionRs.getLong(8))
        }
      };

      return session;
    } finally {
      sessionRs.close();
    }
  }

  async exportSessionToFile(sessionId: string): Promise<string> {
    const session = await this.getSessionById(sessionId);
    if (!session) {
      throw new Error(`Session not found: ${sessionId}`);
    }

    const baseDir = (AppStorage.get('filesDir') as string) || '/data/storage/el2/base/files';
    const exportDir = `${baseDir}/exports`;
    this.ensureDir(exportDir);

    const filePath = `${exportDir}/${sessionId}.json`;
    const file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE | fs.OpenMode.TRUNC);
    try {
      fs.writeSync(file.fd, JSON.stringify(session, null, 2));
    } finally {
      fs.closeSync(file);
    }
    return filePath;
  }

  private async getSamplesBySessionId(sessionId: string): Promise<WorkoutSample[]> {
    if (!this.store) {
      return [];
    }

    const rows: WorkoutSample[] = [];
    const sql = `SELECT ts, elapsed_seconds, steps, heart_rate, distance, calories
      FROM workout_sample WHERE session_id = ? ORDER BY elapsed_seconds ASC`;
    const resultSet = await this.store.querySql(sql, [sessionId]);

    try {
      let hasRow = resultSet.goToFirstRow();
      while (hasRow) {
        rows.push({
          timestamp: Number(resultSet.getLong(0)),
          elapsedSeconds: Number(resultSet.getLong(1)),
          steps: Number(resultSet.getLong(2)),
          heartRate: Number(resultSet.getLong(3)),
          distance: resultSet.getDouble(4),
          calories: Number(resultSet.getLong(5))
        });
        hasRow = resultSet.goToNextRow();
      }
    } finally {
      resultSet.close();
    }

    return rows;
  }

  private ensureDir(path: string): void {
    try {
      fs.accessSync(path);
    } catch (_err) {
      fs.mkdirSync(path);
    }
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
