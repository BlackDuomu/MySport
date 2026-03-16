import router from '@ohos.router'
import { WorkoutManager } from '../manager/WorkoutManager';
import { WorkoutSessionListItem } from '../model/WorkoutSession';

@Entry
@Component
struct HistoryPage {
  @State deviceType: string = AppStorage.get('deviceType') as string;
  @State endpoint: string = (AppStorage.get('uploadEndpoint') as string) || 'http://127.0.0.1:3000/upload';
  @State sessions: WorkoutSessionListItem[] = [];
  @State statusMessage: string = '';

  private manager = WorkoutManager.getInstance();

  async aboutToAppear(): Promise<void> {
    await this.refreshSessions();
  }

  build() {
    Column() {
      if (this.deviceType === 'wearable') {
        this.wearableUI();
      } else {
        this.defaultUI();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.deviceType === 'wearable' ? Color.Black : Color.White)
  }

  @Builder
  wearableUI(): void {
    Column() {
      Text('History')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .margin({ top: 18, bottom: 10 })

      TextInput({ text: this.endpoint, placeholder: 'http://ip:3000/upload' })
        .width('90%')
        .height(38)
        .fontSize(12)
        .onChange((value: string) => {
          this.endpoint = value;
        })

      Row() {
        Button('Refresh')
          .fontSize(12)
          .onClick(async () => {
            await this.refreshSessions();
          })

        Button('Back')
          .fontSize(12)
          .onClick(() => {
            router.replaceUrl({ url: 'pages/Index' });
          })
      }
      .width('90%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 8, bottom: 8 })

      if (this.statusMessage) {
        Text(this.statusMessage)
          .fontSize(10)
          .fontColor('#BFBFBF')
          .width('90%')
          .maxLines(2)
          .margin({ bottom: 8 })
      }

      Scroll() {
        Column() {
          ForEach(this.sessions, (item: WorkoutSessionListItem) => {
            this.sessionCard(item)
          }, (item: WorkoutSessionListItem) => item.sessionId)

          if (this.sessions.length === 0) {
            Text('No sessions yet')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 20 })
          }
        }
        .width('100%')
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 10, right: 10, bottom: 10 })
  }

  @Builder
  defaultUI(): void {
    this.wearableUI();
  }

  @Builder
  private sessionCard(item: WorkoutSessionListItem): void {
    Column() {
      Text(`ID: ${item.sessionId}`)
        .fontSize(11)
        .fontColor(Color.White)
        .maxLines(1)

      Text(`Time ${this.formatTime(item.time)} | Steps ${item.steps} | Dist ${item.distance.toFixed(2)} km`)
        .fontSize(10)
        .fontColor('#CCCCCC')
        .margin({ top: 4, bottom: 8 })

      Row() {
        Button('Resend')
          .fontSize(11)
          .onClick(async () => {
            await this.resend(item.sessionId);
          })

        Button('Export')
          .fontSize(11)
          .onClick(async () => {
            await this.export(item.sessionId);
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('92%')
    .padding(10)
    .margin({ bottom: 10 })
    .backgroundColor('#1E1E1E')
    .borderRadius(10)
  }

  private async refreshSessions(): Promise<void> {
    try {
      this.sessions = await this.manager.listSessions(100);
      this.statusMessage = `Loaded ${this.sessions.length} sessions`;
    } catch (err) {
      this.statusMessage = `Load failed: ${JSON.stringify(err)}`;
    }
  }

  private async resend(sessionId: string): Promise<void> {
    AppStorage.setOrCreate('uploadEndpoint', this.endpoint);
    const result = await this.manager.resendSession(sessionId, this.endpoint);
    if (result.success) {
      this.statusMessage = `Resend ok (${result.statusCode}): ${sessionId}`;
      return;
    }
    this.statusMessage = `Resend failed: ${result.message}`;
  }

  private async export(sessionId: string): Promise<void> {
    try {
      const filePath = await this.manager.exportSession(sessionId);
      this.statusMessage = `Exported: ${filePath}`;
    } catch (err) {
      this.statusMessage = `Export failed: ${JSON.stringify(err)}`;
    }
  }

  private formatTime(seconds: number): string {
    const h = Math.floor(seconds / 3600)
    const m = Math.floor((seconds % 3600) / 60)
    const s = seconds % 60
    return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`
  }
}

