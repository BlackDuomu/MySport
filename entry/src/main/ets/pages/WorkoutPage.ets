// import { AppStorageV2 } from '@kit.ArkUI';
// import deviceInfo from '@ohos.deviceInfo';
import router from '@ohos.router'
import { WorkoutManager } from '../manager/WorkoutManager';

interface GeneratedObjectLiteralInterface_1 {
  time: number;
  steps: number;
  heartRate: number;
  distance: number;
  calories: number;
}

interface SummaryNavigationParams {
  workoutData: string;
  sessionId: string;
  savedSessionId: string;
}

@Entry
@Component
struct WorkoutPage {

  @State message: string = 'Hello World';
  @State deviceType: string = AppStorage.get('deviceType') as string;
  @State time: string = "00:00:00"

  @State running: boolean = false
  private manager = WorkoutManager.getInstance();
  timer: number = -1

  aboutToAppear(): void {
    this.time = this.formatTime(this.manager.workoutData.time)
  }

  aboutToDisappear(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer)
      this.timer = -1
    }
  }

  build() {
    // 根容器占满全屏，背景设为黑色（手表开发惯例）
    Column() {
      if (this.deviceType === 'phone') {
        this.phoneUI();
      } else if (this.deviceType === 'wearable') {
        this.wearableUI();
      } else {
        this.defaultUI();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.deviceType === 'wearable' ? Color.Black : Color.White)
  }
  // 手机界面
  @Builder
  phoneUI() {
    RelativeContainer() {
      Text(this.message + ' (Phone)')
        .id('HelloWorld')
        .fontSize(30)
        .fontWeight(FontWeight.Bold)
        .alignRules({
          center: { anchor: '__container__', align: VerticalAlign.Center },
          middle: { anchor: '__container__', align: HorizontalAlign.Center }
        })
        .onClick(() => {
          this.message = 'Welcome to Phone';
        })
    }
    .height('100%')
    .width('100%')
  }

  // 穿戴设备界面
  @Builder
  wearableUI(): void {
    // 使用全屏容器，确保内容在圆形表盘正中心
    Stack() {
      Column() {
        // 状态标题：位置稍微靠上
        Text("Running")
          .fontSize(16)
          .fontColor(Color.Gray)
          .margin({ bottom: 5 })

        // 核心数据：居中放大显示
        Text(this.time)
          .fontSize(38)
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 15 })

        // 数据矩阵：心率、步数、距离
        Row() {
          Column() {
            Text("Heart").fontSize(10).fontColor(Color.Gray)
            Text(this.manager.workoutData.heartRate.toString()).fontSize(18).fontWeight(FontWeight.Medium)
          }

          Column() {
            Text("Steps").fontSize(10).fontColor(Color.Gray)
            Text(this.manager.workoutData.steps.toString()).fontSize(18).fontWeight(FontWeight.Medium)
          }

          Column() {
            Text("Dist").fontSize(10).fontColor(Color.Gray)
            Text(this.manager.workoutData.distance.toFixed(2)).fontSize(18).fontWeight(FontWeight.Medium)
          }
        }
        .width("100%")
        .justifyContent(FlexAlign.SpaceEvenly)
        .margin({ bottom: 20 })

        // 控制按钮：缩小尺寸以适应圆形底部
        Row() {
          Button(this.running ? "Pause" : "Start")
            .width(65)
            .height(65)
            .type(ButtonType.Circle)
            .fontSize(14)
            .onClick(() => {
              this.toggleWorkout()
            })

          Button("Stop")
            .width(65)
            .height(65)
            .type(ButtonType.Circle)
            .fontSize(14)
            .backgroundColor('#ff4d4f')
            .onClick(() => {
              this.stopWorkoutAndGoSummary()
            })
        }
        .justifyContent(FlexAlign.SpaceAround)
        .width("80%") // 缩窄按钮行宽度，避免触及圆弧边缘

      }
      .width("100%")
      .height("100%")
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .padding(20) // 增加内边距防止贴边
    }
  }

  // 默认界面（平板/TV等）
  @Builder
  defaultUI() {
    Column() {
      Text(this.message + ' (' + AppStorage.get('deviceType') + ')')
        .fontSize(25)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 30 })

      Button('Click Here')
        .width(200)
        .height(60)
        .onClick(() => {
          this.message = 'Welcome to ' + AppStorage.get('deviceType');
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  toggleWorkout(): void {
    if (this.running) {
      if (this.timer !== -1) {
        clearInterval(this.timer)
        this.timer = -1
      }
      this.running = false
      this.manager.pause();
    } else {
      this.running = true
      this.time = this.formatTime(this.manager.workoutData.time)

      this.timer = setInterval(() => {
        // Re-render from manager time to keep WorkoutPage and SummaryPage consistent.
        this.time = this.formatTime(this.manager.workoutData.time)
      }, 1000)
      this.manager.start();
    }
  }

  private async stopWorkoutAndGoSummary(): Promise<void> {
    if (this.timer !== -1) {
      clearInterval(this.timer)
      this.timer = -1
    }
    this.running = false

    const session = await this.manager.finish();
    this.time = this.formatTime(this.manager.workoutData.time)

    const snapshot: GeneratedObjectLiteralInterface_1 = {
      time: this.manager.workoutData.time,
      steps: this.manager.workoutData.steps,
      heartRate: this.manager.workoutData.heartRate,
      distance: this.manager.workoutData.distance,
      calories: this.manager.workoutData.calories
    }

    const params: SummaryNavigationParams = {
      workoutData: JSON.stringify(snapshot),
      sessionId: session?.sessionId ?? '',
      savedSessionId: this.manager.getLastSavedSessionId()
    }

    router.pushUrl({
      url: 'pages/SummaryPage',
      params
    })
  }

  private formatTime(seconds: number): string {
    const h = Math.floor(seconds / 3600)
    const m = Math.floor((seconds % 3600) / 60)
    const s = seconds % 60
    return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`
  }

}
