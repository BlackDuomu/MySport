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
            Text(this.heartRate.toString()).fontSize(18).fontWeight(FontWeight.Medium)
          }

          Column() {
            Text("Steps").fontSize(10).fontColor(Color.Gray)
            Text(this.steps.toString()).fontSize(18).fontWeight(FontWeight.Medium)
          }

          Column() {
            Text("Dist").fontSize(10).fontColor(Color.Gray)
            Text(this.distance.toFixed(2)).fontSize(18).fontWeight(FontWeight.Medium)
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
              router.pushUrl({ url: 'pages/SummaryPage' })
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
