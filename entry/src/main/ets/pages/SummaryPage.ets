import router from '@ohos.router'

@Entry
@Component
struct SummaryPage {
  @State message: string = 'Hello World';
  // 确保设备类型获取逻辑正确，此处保留你的 AppStorage 获取方式
  @State deviceType: string = AppStorage.get('deviceType') as string;

  @State time: string = "00:25:30"
  @State steps: number = 3500
  @State distance: number = 2.8
  @State calories: number = 120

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
            this.dataRow("Time", this.time)
            this.dataRow("Steps", this.steps.toString())
            this.dataRow("Distance", this.distance.toFixed(2) + " km")
            this.dataRow("Calories", this.calories + " kcal")
          }
          .width("88%") // 宽度适中，避免两侧文字贴边
          .margin({ bottom: 20 })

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

      // 使用 Blank 自动填充中间空间，让文字分布在两头
      Blank()

      Text(value)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.White)
    }
    .width("100%")
    .margin({ bottom: 12 })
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