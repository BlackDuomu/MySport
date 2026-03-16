import router from '@ohos.router'
import { WorkoutData } from '../model/WorkoutData';

interface SummaryPageParams {
  workoutData?: string;
  sessionId?: string;
  savedSessionId?: string;
}

@Entry
@Component
struct SummaryPage {
  @State message: string = 'Hello World';
  @State deviceType: string = AppStorage.get('deviceType') as string;

  @State workoutData: WorkoutData = new WorkoutData();
  @State sessionId: string = '';
  @State savedSessionId: string = '';

  aboutToAppear() {
    const params = (router.getParams() as SummaryPageParams) || {};
    const workoutDataStr = params.workoutData;
    this.sessionId = params.sessionId ?? '';
    this.savedSessionId = params.savedSessionId ?? '';

    if (!workoutDataStr) {
      return
    }

    try {
      const parsedData = JSON.parse(workoutDataStr) as Partial<WorkoutData>;
      this.workoutData.time = Number(parsedData.time ?? 0);
      this.workoutData.steps = Number(parsedData.steps ?? 0);
      this.workoutData.heartRate = Number(parsedData.heartRate ?? 0);
      this.workoutData.distance = Number(parsedData.distance ?? 0);
      this.workoutData.calories = Number(parsedData.calories ?? 0);
    } catch (_error) {
      this.workoutData.reset()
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

  // --- 穿戴设备界面 (优化重点) ---
  @Builder
  wearableUI() {
    Stack() {
      // 使用 Scroll 解决内容过多显示不全的问题
      Scroll() {
        Column() {
          Text("Workout Summary")
            .fontSize(20) // 适配表盘字号
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ top: 35, bottom: 20 }) // 顶部预留安全区

          Column() {
            this.dataRow("Time", this.formatTime(this.workoutData.time))
            this.dataRow("Steps", this.workoutData.steps.toString())
            this.dataRow("Distance", this.workoutData.distance.toFixed(2) + " km")
            this.dataRow("Calories", this.workoutData.calories + " kcal")
            this.dataRow("Session", this.sessionId || "-")
          }
          .width("88%") // 宽度适中，避免两侧文字贴边
          .margin({ bottom: 20 })

          if (this.savedSessionId) {
            Text('Saved in RDB: ' + this.savedSessionId)
              .fontSize(10)
              .fontColor('#BFBFBF')
              .width('88%')
              .margin({ bottom: 16 })
          }

          Button("Back Home")
            .width('75%')
            .height(42)
            .fontSize(14)
            .backgroundColor('#333333') // 深色背景更高级
            .margin({ bottom: 40 }) // 底部预留滑动缓冲，防止切角
            .onClick(() => {
              router.replaceUrl({
                url: 'pages/Index'
              })
            })
        }
        .width("100%")
      }
      .scrollBar(BarState.Off) // 隐藏滚动条
    }
    .width("100%")
    .height("100%")
  }

  // --- 数据行组件 (针对手表优化) ---
  @Builder
  dataRow(title: string, value: string): void {
    Row() {
      Text(title)
        .fontSize(14)
        .fontColor('#CCCCCC')

      Blank()

      Text(value)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.White)
    }
    .width("100%")
    .margin({ bottom: 12 })
  }

  // 时间格式化方法
  private formatTime(seconds: number): string {
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor((seconds % 3600) / 60);
    const secs = seconds % 60;
    return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  }

  // --- 手机界面 ---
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

  // --- 默认界面 ---
  @Builder
  defaultUI() {
    Column() {
      Text(this.message + ' (' + (AppStorage.get('deviceType') ?? 'Unknown') + ')')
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
}