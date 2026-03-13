import { router } from '@kit.ArkUI';
import { storageUtil } from '../common/utils/StorageUtil';

@Entry
@Component
struct Index {
  @State questionCount: number = 10;
  @State wrongQuestionCount: number = 0;
  private countOptions: number[] = [10, 20, 30, 40, 50, 60, 70, 80, 90, 100];

  aboutToAppear(): void {
    this.loadWrongQuestionCount();
  }

  async loadWrongQuestionCount(): Promise<void> {
    const groups = await storageUtil.getWrongQuestions();
    let total = 0;
    groups.forEach(g => {
      total += g.questions.length;
    });
    this.wrongQuestionCount = total;
  }

  build() {
    Column() {
      this.TitleSection()
      this.CountSelectorSection()
      this.ActionButtonsSection()
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      angle: 135,
      colors: [
        ['#FFE5E5', 0],
        ['#E8F4F8', 0.5],
        ['#FFF9E6', 1]
      ]
    })
  }

  @Builder
  TitleSection() {
    Column() {
      Text('🧮')
        .fontSize(60)
        .margin({ bottom: 10 })

      Text('算术小达人')
        .fontSize(36)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FF6B6B')
        .textShadow({
          radius: 2,
          color: '#FFB6B6',
          offsetX: 2,
          offsetY: 2
        })

      Text('每天练习，进步多多！')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ top: 8 })
    }
    .width('100%')
    .padding({ top: 60, bottom: 40 })
  }

  @Builder
  CountSelectorSection() {
    Column() {
      Text('选择题目数量')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .margin({ bottom: 20 })

      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center }) {
        ForEach(this.countOptions, (count: number) => {
          Button(`${count}`)
            .width(60)
            .height(50)
            .fontSize(16)
            .fontColor(this.questionCount === count ? '#FFFFFF' : '#666666')
            .backgroundColor(this.questionCount === count ? '#FF6B6B' : '#FFFFFF')
            .borderRadius(25)
            .border({
              width: 2,
              color: this.questionCount === count ? '#FF6B6B' : '#E0E0E0'
            })
            .shadow(this.questionCount === count ? {
              radius: 8,
              color: '#FF6B6B40',
              offsetX: 0,
              offsetY: 4
            } : undefined)
            .margin({ left: 5, right: 5, bottom: 10 })
            .onClick(() => {
              this.questionCount = count;
            })
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20 })

      Text(`${this.questionCount} 道题`)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#4ECDC4')
        .margin({ top: 20 })
    }
    .width('100%')
    .padding({ left: 20, right: 20 })
  }

  @Builder
  ActionButtonsSection() {
    Column() {
      Button() {
        Row() {
          Text('🎯')
            .fontSize(24)
          Text('开始练习')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .margin({ left: 10 })
        }
      }
      .width('80%')
      .height(60)
      .backgroundColor('#FF6B6B')
      .borderRadius(30)
      .shadow({
        radius: 15,
        color: '#FF6B6B60',
        offsetX: 0,
        offsetY: 8
      })
      .onClick(() => {
        router.pushUrl({
          url: 'pages/PracticePage',
          params: {
            questionCount: this.questionCount
          } as PracticeParams
        });
      })

      Button() {
        Row() {
          Text('📚')
            .fontSize(24)
          Text('错题本')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .margin({ left: 10 })
          if (this.wrongQuestionCount > 0) {
            Text(`${this.wrongQuestionCount}`)
              .fontSize(14)
              .fontColor('#FF6B6B')
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .margin({ left: 8 })
          }
        }
      }
      .width('80%')
      .height(60)
      .backgroundColor('#4ECDC4')
      .borderRadius(30)
      .shadow({
        radius: 15,
        color: '#4ECDC460',
        offsetX: 0,
        offsetY: 8
      })
      .margin({ top: 20 })
      .onClick(() => {
        router.pushUrl({
          url: 'pages/WrongBookPage'
        });
      })
    }
    .width('100%')
    .padding({ top: 40 })
  }
}

interface PracticeParams {
  questionCount: number;
}
