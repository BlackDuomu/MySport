import geoLocationManager from '@ohos.geoLocationManager';

export class LocationService {
  private lastLat: number = 0;
  private lastLon: number = 0;
  private totalDistance: number = 0;
  private isListening: boolean = false;

  // 启动定位
  start(callback: (lat: number, lon: number) => void): void {
    if (this.isListening) return;

    // 针对新版 API 调整：使用简单的对象结构，避免使用未定义的策略类
    let request: geoLocationManager.LocationRequest = {
      'priority': 0x203, // 0x203 对应 PRIORITY_ACCURACY，最稳妥的兼容写法
      'timeInterval': 2,
      'distanceInterval': 2,
      'maxAccuracy': 0
    };

    try {
      geoLocationManager.on('locationChange', request, (location: geoLocationManager.Location) => {
        this.handleLocationUpdate(location, callback);
      });
      this.isListening = true;
    } catch (err) {
      console.error(`Start location failed: ${JSON.stringify(err)}`);
    }
  }

  private handleLocationUpdate(location: geoLocationManager.Location, callback: (lat: number, lon: number) => void): void {
    const lat = location.latitude;
    const lon = location.longitude;

    if (this.lastLat !== 0 && this.lastLon !== 0) {
      const d = this.calculateDistance(this.lastLat, this.lastLon, lat, lon);
      // 过滤掉小于 2 米的噪声，防止原地抖动导致里程增加
      if (d > 0.002) {
        this.totalDistance += d;
      }
    }

    this.lastLat = lat;
    this.lastLon = lon;
    callback(lat, lon);
  }

  stop(): void {
    if (this.isListening) {
      geoLocationManager.off('locationChange');
      this.isListening = false;
    }
  }

  getDistance(): number {
    return Number(this.totalDistance.toFixed(3));
  }

  private calculateDistance(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371; // 地球半径 (km)
    const dLat = (lat2 - lat1) * Math.PI / 180;
    const dLon = (lon2 - lon1) * Math.PI / 180;
    const a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
      Math.sin(dLon / 2) * Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }
}