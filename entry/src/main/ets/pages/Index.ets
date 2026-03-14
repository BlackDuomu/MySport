// import { AppStorageV2 } from '@kit.ArkUI';
// import deviceInfo from '@ohos.deviceInfo';
import router from '@ohos.router'

@Entry
@Component
struct Index {

  @State message: string = 'Hello World';
  @State deviceType: string = AppStorage.get('deviceType') as string;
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
    // 使用 Stack 确保内容在屏幕绝对居中
    Stack() {
      Column() {
        Text("Workout")
          .fontSize(24) // 适当调小字号
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: '5%' }) // 使用百分比间距更具弹性

        Button("Start Running")
          .width('80%')  // 宽度随屏幕比例调整
          .height(45)    // 适当减小高度
          .margin({ bottom: 12 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/WorkoutPage' })
          })

        Button("History")
          .width('80%')
          .height(45)
          .onClick(() => {
            router.pushUrl({ url: 'pages/SummaryPage' })
          })
      }
      .width("100%") // 容器占满全屏
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width("100%")
    .height("100%")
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
}
