// import { AppStorageV2 } from '@kit.ArkUI';
// import deviceInfo from '@ohos.deviceInfo';
import router from '@ohos.router'

@Entry
@Component
struct WorkoutPage {

  @State message: string = 'Hello World';
  @State deviceType: string = AppStorage.get('deviceType') as string;
  @State time: string = "00:00:00"
  @State heartRate: number = 0
  @State steps: number = 0
  @State distance: number = 0

  @State running: boolean = false

  seconds: number = 0
  timer: number = -1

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

      Text("Running")
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 10 })

      Text(this.time)
        .fontSize(40)
        .margin({ bottom: 20 })

      Row() {

        Column() {
          Text("Heart")
            .fontSize(12)
          Text(this.heartRate.toString())
            .fontSize(22)
        }

        Column() {
          Text("Steps")
            .fontSize(12)
          Text(this.steps.toString())
            .fontSize(22)
        }

        Column() {
          Text("Dist")
            .fontSize(12)
          Text(this.distance.toFixed(2) + " km")
            .fontSize(22)
        }

      }
      .width("90%")
      .justifyContent(FlexAlign.SpaceAround)
      .margin({ bottom: 30 })


      Row() {

        Button(this.running ? "Pause" : "Start")
          .width(100)
          .height(100)
          .type(ButtonType.Circle)
          .onClick(()=>{
            this.toggleWorkout()
          })

        Button("Stop")
          .width(100)
          .height(100)
          .type(ButtonType.Circle)
          .backgroundColor('#ff4d4f')
          .onClick(()=>{
            router.pushUrl({
              url:'pages/SummaryPage'
            })
          })

      }
      .justifyContent(FlexAlign.SpaceAround)
      .width("80%")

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

  toggleWorkout(): void {

    if(this.running){

      clearInterval(this.timer)
      this.running = false

    }else{

      this.running = true

      this.timer = setInterval(()=>{

        this.seconds++

        let h = Math.floor(this.seconds/3600)
        let m = Math.floor((this.seconds%3600)/60)
        let s = this.seconds%60

        this.time =
          String(h).padStart(2,'0') + ":" +
          String(m).padStart(2,'0') + ":" +
          String(s).padStart(2,'0')

      },1000)

    }

  }

}
