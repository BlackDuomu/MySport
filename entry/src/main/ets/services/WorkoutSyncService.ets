import distributedKVStore from '@ohos.data.distributedData';
import { BusinessError } from '@ohos.base';
import common from '@ohos.app.ability.common';
import { WorkoutSession } from '../model/WorkoutSession';

export interface SyncResult {
  success: boolean;
  statusCode: number;
  message: string;
}

export class WorkoutSyncService {
  private static instance: WorkoutSyncService;
  private kvStore: distributedKVStore.SingleKVStore | null = null;
  private initPromise: Promise<void> | null = null;

  static getInstance(): WorkoutSyncService {
    if (!WorkoutSyncService.instance) {
      WorkoutSyncService.instance = new WorkoutSyncService();
    }
    return WorkoutSyncService.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.kvStore || this.initPromise) {
      if (this.initPromise) {
        await this.initPromise;
      }
      return;
    }

    this.initPromise = (async () => {
      const config: distributedKVStore.KVManagerConfig = {
        bundleName: context.abilityInfo.bundleName,
        userInfo: {
          userId: '0',
          userType: distributedKVStore.UserType.SAME_USER_ID
        }
      };

      const manager = await distributedKVStore.createKVManager(config);
      const options: distributedKVStore.Options = {
        createIfMissing: true,
        encrypt: false,
        backup: false,
        autoSync: true,
        kvStoreType: distributedKVStore.KVStoreType.SINGLE_VERSION,
        securityLevel: distributedKVStore.SecurityLevel.S1
      };

      this.kvStore = await manager.getKVStore<distributedKVStore.SingleKVStore>('workout_sync_store', options);
    })();

    try {
      await this.initPromise;
    } finally {
      this.initPromise = null;
    }
  }

  async publishSessionToPhone(session: WorkoutSession): Promise<SyncResult> {
    if (this.initPromise) {
      await this.initPromise;
    }
    if (!this.kvStore) {
      return {
        success: false,
        statusCode: -1,
        message: 'distributed store not initialized'
      };
    }

    try {
      const key = `session:${session.sessionId}`;
      const payload = JSON.stringify(session);
      await this.putValue(key, payload);
      return {
        success: true,
        statusCode: 200,
        message: 'session published to distributed store'
      };
    } catch (err) {
      const error = err as BusinessError;
      return {
        success: false,
        statusCode: -1,
        message: `${error.code ?? -1}: ${error.message ?? 'publish failed'}`
      };
    }
  }

  async pullSessionsFromWatch(): Promise<WorkoutSession[]> {
    if (this.initPromise) {
      await this.initPromise;
    }
    if (!this.kvStore) {
      return [];
    }

    const entries = await this.getEntries('session:');
    const sessions: WorkoutSession[] = [];
    for (const entry of entries) {
      try {
        if (typeof entry.value !== 'string') {
          continue;
        }
        sessions.push(JSON.parse(entry.value) as WorkoutSession);
      } catch (_err) {
      }
    }
    return sessions;
  }

  private async putValue(key: string, value: string): Promise<void> {
    if (!this.kvStore) {
      throw new Error('kvStore is null');
    }
    await new Promise<void>((resolve, reject) => {
      this.kvStore!.put(key, value, (err) => {
        if (err) {
          reject(err);
          return;
        }
        resolve();
      });
    });
  }

  private async getEntries(prefix: string): Promise<distributedKVStore.Entry[]> {
    if (!this.kvStore) {
      return [];
    }
    return await new Promise<distributedKVStore.Entry[]>((resolve, reject) => {
      this.kvStore!.getEntries(prefix, (err, data) => {
        if (err) {
          reject(err);
          return;
        }
        resolve(data);
      });
    });
  }
}
