import http from '@ohos.net.http';
import { BusinessError } from '@ohos.base';
import { WorkoutSession } from '../model/WorkoutSession';

export interface SyncResult {
  success: boolean;
  statusCode: number;
  message: string;
}

export class WorkoutSyncService {
  buildPayload(session: WorkoutSession): string {
    return JSON.stringify({
      type: 'workout_session',
      generatedAt: Date.now(),
      data: session
    });
  }

  async uploadSession(endpoint: string, session: WorkoutSession): Promise<SyncResult> {
    const payload = this.buildPayload(session);
    const httpRequest = http.createHttp();

    try {
      const response = await httpRequest.request(endpoint, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json'
        },
        extraData: payload,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 10000,
        readTimeout: 15000
      });

      const ok = response.responseCode >= 200 && response.responseCode < 300;
      return {
        success: ok,
        statusCode: response.responseCode,
        message: String(response.result ?? '')
      };
    } catch (err) {
      const error = err as BusinessError;
      return {
        success: false,
        statusCode: -1,
        message: `${error.code ?? -1}: ${error.message ?? 'upload failed'}`
      };
    } finally {
      httpRequest.destroy();
    }
  }
}

