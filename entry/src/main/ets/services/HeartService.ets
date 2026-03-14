import sensor from '@ohos.sensor';

/**
 * 心率数据接口定义
 */
interface HeartRateData {
  heartRate: number;
}

export class HeartService {
  // 1. 使用单例模式或确保 listener 是唯一的
  private listener?: (data: HeartRateData) => void ;
  private heartRate: number = 0;
  private isRunning: boolean = false;

  /**
   * 启动心率监测
   * @param callback 数据回调
   * @param interval 采样间隔（单位：纳秒/枚举），默认选常规频率
   */
  start(callback: (rate: number) => void, interval: number = 200000000): void {
    if (this.isRunning) {
      console.warn('HeartService is already running.');
      return;
    }

    // 2. 显式定义监听函数，避免 any
    this.listener = (data: HeartRateData) => {
      if (data && data.heartRate > 0) {
        this.heartRate = data.heartRate;
        callback(this.heartRate);
      }
    };

    try {
      // 3. 增加配置参数，提高控制力
      sensor.on(sensor.SensorId.HEART_RATE, this.listener, { interval: interval });
      this.isRunning = true;
      console.info('Heart rate sensor started.');
    } catch (error) {
      console.error(`Failed to start heart rate sensor. Code: ${error.code}, Message: ${error.message}`);
    }
  }

  /**
   * 停止监测并清理资源
   */
  stop(): void {
    if (!this.isRunning || !this.listener) {
      return;
    }

    try {
      sensor.off(sensor.SensorId.HEART_RATE, this.listener);
      this.listener = undefined; // 4. 彻底解绑引用，利于 GC
      this.isRunning = false;
      console.info('Heart rate sensor stopped.');
    } catch (error) {
      console.error(`Failed to stop heart rate sensor. Code: ${error.code}, Message: ${error.message}`);
    }
  }

  getHeartRate(): number {
    return this.heartRate;
  }
}