import { WorkoutSample } from './WorkoutSample';

export interface WorkoutSummary {
  time: number;
  steps: number;
  heartRate: number;
  distance: number;
  calories: number;
}

export interface WorkoutSession {
  sessionId: string;
  deviceType: string;
  startTimestamp: number;
  endTimestamp: number;
  samples: WorkoutSample[];
  summary: WorkoutSummary;
}

export interface WorkoutSessionListItem {
  sessionId: string;
  deviceType: string;
  startTimestamp: number;
  endTimestamp: number;
  time: number;
  steps: number;
  heartRate: number;
  distance: number;
  calories: number;
}

