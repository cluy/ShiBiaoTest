import { router } from '@kit.ArkUI';
import { getConfig, isDev, isUat } from '../config/AppConfig';

@Entry
@Component
struct Index {
  @State selectedCount: number = 20;
  @State showSettings: boolean = false;
  @State includeAdd: boolean = true;
  @State includeSubtract: boolean = true;
  @State includeMultiply: boolean = false;
  @State includeDivide: boolean = false;

  private questionCounts: number[] = [10, 20, 30, 50, 80, 100];
  private config = getConfig();

  build() {
    Column() {
      // 环境标识（仅在非生产环境显示）
      if (isDev() || isUat()) {
        Row() {
          Text(this.config.envName)
            .fontSize(12)
            .fontColor('#FFFFFF')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor(isDev() ? '#FF6B6B' : '#4D96FF')
            .borderRadius(10)
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
        .padding({ right: 20, top: 10 })
      }

      // 标题区域
      Column() {
        Text('🌈')
          .fontSize(60)
          .margin({ bottom: 10 })

        Text(this.config.appName)
          .fontSize(36)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF8C42')

        Text('和数字做朋友')
          .fontSize(18)
          .fontColor('#666666')
          .margin({ top: 5 })
      }
      .margin({ top: isDev() || isUat() ? 20 : 60, bottom: 40 })

      // 题目数量选择
      Column() {
        Text('今天想做几道题呢？')
          .fontSize(20)
          .fontColor('#333333')
          .margin({ bottom: 20 })

        Grid() {
          ForEach(this.questionCounts, (count: number) => {
            GridItem() {
              Text(`${count}道`)
                .fontSize(18)
                .fontWeight(this.selectedCount === count ? FontWeight.Bold : FontWeight.Normal)
                .fontColor(this.selectedCount === count ? '#FFFFFF' : '#333333')
            }
            .width(80)
            .height(50)
            .backgroundColor(this.selectedCount === count ? '#FF8C42' : '#FFFFFF')
            .borderRadius(25)
            .border({
              width: 2,
              color: this.selectedCount === count ? '#FF8C42' : '#E0E0E0'
            })
            .onClick(() => {
              this.selectedCount = count;
            })
          })
        }
        .columnsTemplate('1fr 1fr 1fr')
        .rowsTemplate('1fr 1fr')
        .columnsGap(15)
        .rowsGap(15)
        .width('100%')
        .height(120)
      }
      .padding(20)
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .margin({ left: 20, right: 20, bottom: 20 })
      .shadow({
        radius: 10,
        color: 'rgba(0,0,0,0.1)',
        offsetX: 0,
        offsetY: 5
      })

      // 运算类型选择
      Column() {
        Text('选择运算类型')
          .fontSize(20)
          .fontColor('#333333')
          .margin({ bottom: 15 })

        Row() {
          this.OperationButton('➕ 加法', this.includeAdd, (value) => { this.includeAdd = value; })
          this.OperationButton('➖ 减法', this.includeSubtract, (value) => { this.includeSubtract = value; })
        }
        .justifyContent(FlexAlign.SpaceAround)
        .width('100%')
        .margin({ bottom: 10 })

        Row() {
          this.OperationButton('✖️ 乘法', this.includeMultiply, (value) => { this.includeMultiply = value; })
          this.OperationButton('➗ 除法', this.includeDivide, (value) => { this.includeDivide = value; })
        }
        .justifyContent(FlexAlign.SpaceAround)
        .width('100%')
      }
      .padding(20)
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .margin({ left: 20, right: 20, bottom: 20 })
      .shadow({
        radius: 10,
        color: 'rgba(0,0,0,0.1)',
        offsetX: 0,
        offsetY: 5
      })

      // 开始练习按钮
      Button() {
        Row() {
          Text('🚀')
            .fontSize(30)
            .margin({ right: 10 })
          Text('开始练习')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
        }
      }
      .width('80%')
      .height(60)
      .backgroundColor('#6BCB77')
      .borderRadius(30)
      .margin({ top: 20, bottom: 15 })
      .onClick(() => {
        if (!this.includeAdd && !this.includeSubtract && !this.includeMultiply && !this.includeDivide) {
          return;
        }
        router.pushUrl({
          url: 'pages/Practice',
          params: {
            questionCount: this.selectedCount,
            includeAdd: this.includeAdd,
            includeSubtract: this.includeSubtract,
            includeMultiply: this.includeMultiply,
            includeDivide: this.includeDivide
          }
        });
      })

      // 错题本按钮
      Button() {
        Row() {
          Text('📚')
            .fontSize(24)
            .margin({ right: 10 })
          Text('错题本')
            .fontSize(20)
            .fontColor('#4D96FF')
        }
      }
      .width('60%')
      .height(50)
      .backgroundColor('#FFFFFF')
      .border({ width: 2, color: '#4D96FF' })
      .borderRadius(25)
      .margin({ top: 10 })
      .onClick(() => {
        router.pushUrl({
          url: 'pages/WrongBook'
        });
      })

      Blank()

      // 底部装饰
      Text('🌟 每天进步一点点 🌟')
        .fontSize(16)
        .fontColor('#999999')
        .margin({ bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF9E6')
  }

  @Builder
  OperationButton(text: string, isSelected: boolean, onChange: (value: boolean) => void) {
    Button() {
      Text(text)
        .fontSize(16)
        .fontColor(isSelected ? '#FFFFFF' : '#666666')
    }
    .width(120)
    .height(45)
    .backgroundColor(isSelected ? '#4D96FF' : '#F5F5F5')
    .borderRadius(22)
    .onClick(() => {
      onChange(!isSelected);
    })
  }
}
