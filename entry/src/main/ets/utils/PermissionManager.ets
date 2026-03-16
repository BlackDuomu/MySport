import abilityAccessCtrl, { PermissionRequestResult, Permissions } from '@ohos.abilityAccessCtrl';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';

export class PermissionManager {
  // 使用静态属性，通过类名直接访问，不再需要 this.REQUIRED_PERMISSIONS
  private static readonly REQUIRED_PERMISSIONS: Array<Permissions> = [
    'ohos.permission.ACTIVITY_MOTION' as Permissions,
    'ohos.permission.READ_HEALTH_DATA' as Permissions,
    'ohos.permission.LOCATION' as Permissions,
    'ohos.permission.APPROXIMATELY_LOCATION' as Permissions,
    'ohos.permission.DISTRIBUTED_DATASYNC' as Permissions
  ];

  // 静态方法，不再使用 this
  static async requestPermissions(context: common.UIAbilityContext): Promise<boolean> {
    const atManager = abilityAccessCtrl.createAtManager();
    try {
      // 这里的 PermissionManager.REQUIRED_PERMISSIONS 是显式引用，符合 ArkTS 规范
      const result: PermissionRequestResult = await atManager.requestPermissionsFromUser(
        context,
        PermissionManager.REQUIRED_PERMISSIONS
      );
      return result.authResults.every((item: number) => item === 0);
    } catch (err) {
      const error = err as BusinessError;
      console.error('权限请求异常: ' + error.message);
      return false;
    }
  }
}