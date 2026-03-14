// import { AppStorageV2 } from '@kit.ArkUI';
// import deviceInfo from '@ohos.deviceInfo';
import router from '@ohos.router'

@Entry
@Component
struct SummaryPage {

  @State message: string = 'Hello World';
  @State deviceType: string = AppStorage.get('deviceType') as string;

  @State time: string = "00:25:30"
  @State steps: number = 3500
  @State distance: number = 2.8
  @State calories: number = 120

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

      Text("Workout Summary")
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 30 })

      Column() {

        this.dataRow("Time", this.time)

        this.dataRow("Steps", this.steps.toString())

        this.dataRow("Distance", this.distance + " km")

        this.dataRow("Calories", this.calories + " kcal")

      }
      .width("80%")
      .margin({ bottom: 40 })

      Button("Back Home")
        .width(180)
        .height(60)
        .onClick(()=>{
          router.replaceUrl({
            url:'pages/Index'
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

  @Builder
  dataRow(title:string,value:string): void {

    Row() {

      Text(title)
        .fontSize(18)

      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)

    }
    .width("100%")
    .justifyContent(FlexAlign.SpaceBetween)
    .margin({ bottom: 10 })

  }

}
