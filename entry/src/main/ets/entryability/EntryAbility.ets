import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
// import { AppStorageV2 } from '@kit.ArkUI';
import deviceInfo from '@ohos.deviceInfo';

import { PermissionManager } from '../utils/PermissionManager';
import common from '@ohos.app.ability.common';
import { WorkoutRecordRepository } from '../services/WorkoutRecordRepository';
import { WorkoutSyncService } from '../services/WorkoutSyncService';

const DOMAIN = 0x0000;



export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');

    AppStorage.setOrCreate('deviceType', deviceInfo.deviceType);
    AppStorage.setOrCreate('filesDir', this.context.filesDir);
    WorkoutRecordRepository.getInstance().init(this.context).catch((err: Error) => {
      hilog.error(DOMAIN, 'testTag', 'RDB init failed: %{public}s', err.message);
    });
    WorkoutSyncService.getInstance().init(this.context).catch((err: Error) => {
      hilog.error(DOMAIN, 'testTag', 'Sync init failed: %{public}s', err.message);
    });
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');
    initAppPermissions(this.context);


    if (deviceInfo.deviceType === 'wearable') {
      windowStage.loadContent('pages/Index', (err) => {
        if (err.code) {
          hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
          return;
        }
        hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
      });
    } else {
      windowStage.loadContent('pages/HistoryPage', (err) => {
        if (err.code) {
          hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
          return;
        }
        hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
      });

   
  }


  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}

async function initAppPermissions(context: common.UIAbilityContext) {
  const granted = await PermissionManager.requestPermissions(context);
  if (granted) {
    // 权限成功，启动你的 HeartService 或 LocationService
    console.info("服务初始化中...");
  } else {
    // 提示用户权限未开，建议引导去设置页
    console.error("缺少必要权限，功能受限");
  }
}