import { WorkoutSession } from '../model/WorkoutSession';

export class WorkoutSyncService {
  buildPayload(session: WorkoutSession): string {
    return JSON.stringify({
      type: 'workout_session',
      generatedAt: Date.now(),
      data: session
    });
  }

  // Placeholder: implement LAN/cloud upload later.
  syncToPhoneOrPc(_payload: string): boolean {
    return false;
  }
}

