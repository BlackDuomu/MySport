// import { AppStorageV2 } from '@kit.ArkUI';
// import deviceInfo from '@ohos.deviceInfo';
import router from '@ohos.router'

@Entry
@Component
struct Index {

  @State message: string = 'Hello World';
  @State deviceType: string = AppStorage.get('deviceType') as string;

  build(): void {


    // 根据设备类型渲染不同界面
    if (this.deviceType === 'phone') {
      this.phoneUI();
    } else if (this.deviceType === 'wearable') {
     this.wearableUI();
    } else {
     this.defaultUI();
    }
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
    Column() {

      Text("Workout")
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 40 })

      Button("Start Running")
        .width(180)
        .height(60)
        .margin({ bottom: 20 })
        .onClick(()=>{
          router.pushUrl({
            url: 'pages/WorkoutPage'
          })
        })

      Button("History")
        .width(180)
        .height(60)
        .onClick(()=>{
          router.pushUrl({
            url: 'pages/SummaryPage'
          })
        })

    }
    .width("100%")
    .height("100%")
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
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
