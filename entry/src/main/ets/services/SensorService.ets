import sensor from '@ohos.sensor';

// 定义计步器数据接口，确保类型安全
interface PedometerData {
  steps: number;
}

export class SensorService {
  // 存储监听回调，类型明确为 (data: PedometerData) => void
  private pedometerListener: ((data: PedometerData) => void) | null = null;
  private currentSteps: number = 0;

  /**
   * 启动原生计步器监听
   * @param callback 步数更新时的回调函数
   */
  startPedometer(callback: (steps: number) => void): void {
    // 1. 定义监听回调
    this.pedometerListener = (data: PedometerData) => {
      // 鸿蒙原生 Pedometer 返回的是从系统启动后的总步数或本次监听累加步数
      this.currentSteps = data.steps;
      callback(this.currentSteps);
    };

    try {
      // 2. 订阅计步器传感器
      // 使用 sensor.SensorId.PEDOMETER
      sensor.on(sensor.SensorId.PEDOMETER, this.pedometerListener, {
        interval: 100000000 // 采样间隔，单位纳秒 (100ms)
      });
      console.info('Pedometer sensor started successfully');
    } catch (error) {
      console.error(`Pedometer failed to start. Code: ${error.code}, Message: ${error.message}`);
    }
  }

  /**
   * 停止计步器监听
   */
  stopPedometer(): void {
    if (this.pedometerListener) {
      try {
        sensor.off(sensor.SensorId.PEDOMETER, this.pedometerListener);
        this.pedometerListener = null;
        console.info('Pedometer sensor stopped');
      } catch (error) {
        console.error(`Pedometer failed to stop. Code: ${error.code}, Message: ${error.message}`);
      }
    }
  }

  /**
   * 获取当前步数
   */
  getSteps(): number {
    return this.currentSteps;
  }
}