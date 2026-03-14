// model/WorkoutData.ets
@Observed
export class WorkoutData {
  time: number = 0;
  steps: number = 0;
  heartRate: number = 0;
  distance: number = 0;
  calories: number = 0;

  // 增加重置方法，方便复用
  reset() {
    this.time = 0;
    this.steps = 0;
    this.heartRate = 0;
    this.distance = 0;
    this.calories = 0;
  }
}