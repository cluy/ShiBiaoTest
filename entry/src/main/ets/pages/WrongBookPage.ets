import { router } from '@kit.ArkUI';
import { WrongQuestionGroup, WrongQuestion } from '../common/models/Question';
import { storageUtil } from '../common/utils/StorageUtil';

@Entry
@Component
struct WrongBookPage {
  @State wrongQuestionGroups: WrongQuestionGroup[] = [];
  @State expandedGroups: Set<string> = new Set();
  @State isLoading: boolean = true;

  async aboutToAppear(): Promise<void> {
    await this.loadWrongQuestions();
  }

  async loadWrongQuestions(): Promise<void> {
    this.isLoading = true;
    this.wrongQuestionGroups = await storageUtil.getWrongQuestions();
    this.isLoading = false;
  }

  toggleGroup(date: string): void {
    if (this.expandedGroups.has(date)) {
      this.expandedGroups.delete(date);
    } else {
      this.expandedGroups.add(date);
    }
    this.expandedGroups = new Set(this.expandedGroups);
  }

  async clearGroup(date: string): Promise<void> {
    await storageUtil.removeWrongQuestions(date);
    await this.loadWrongQuestions();
  }

  startPractice(group: WrongQuestionGroup): void {
    router.pushUrl({
      url: 'pages/PracticePage',
      params: {
        isWrongBookPractice: true,
        wrongQuestions: group.questions,
        wrongBookDate: group.date
      } as WrongBookParams
    });
  }

  formatDateDisplay(dateStr: string): string {
    const today = new Date();
    const todayStr = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;

    if (dateStr === todayStr) {
      return '今天';
    }

    const yesterday = new Date(today);
    yesterday.setDate(yesterday.getDate() - 1);
    const yesterdayStr = `${yesterday.getFullYear()}-${String(yesterday.getMonth() + 1).padStart(2, '0')}-${String(yesterday.getDate()).padStart(2, '0')}`;

    if (dateStr === yesterdayStr) {
      return '昨天';
    }

    return dateStr;
  }

  build() {
    Column() {
      this.Header()

      if (this.isLoading) {
        this.LoadingView()
      } else if (this.wrongQuestionGroups.length === 0) {
        this.EmptyView()
      } else {
        this.WrongQuestionsList()
      }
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
  Header() {
    Row() {
      Button() {
        Text('←')
          .fontSize(28)
          .fontColor('#FF6B6B')
      }
      .width(50)
      .height(50)
      .backgroundColor('#FFFFFF')
      .borderRadius(25)
      .onClick(() => {
        router.back();
      })

      Text('📚 错题本')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FF6B6B')
        .margin({ left: 20 })

      Blank()
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 20, bottom: 10 })
  }

  @Builder
  LoadingView() {
    Column() {
      LoadingProgress()
        .width(50)
        .height(50)
        .color('#FF6B6B')

      Text('加载中...')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ top: 10 })
    }
    .width('100%')
    .height('80%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  EmptyView() {
    Column() {
      Text('🎉')
        .fontSize(80)

      Text('暂无错题')
        .fontSize(24)
        .fontColor('#666666')
        .margin({ top: 20 })

      Text('继续保持，你很棒！')
        .fontSize(16)
        .fontColor('#999999')
        .margin({ top: 10 })
    }
    .width('100%')
    .height('80%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  WrongQuestionsList() {
    List() {
      ForEach(this.wrongQuestionGroups, (group: WrongQuestionGroup) => {
        ListItem() {
          this.WrongQuestionGroupItem(group)
        }
      })
    }
    .width('100%')
    .layoutWeight(1)
    .padding({ left: 15, right: 15, top: 10, bottom: 20 })
    .divider({
      strokeWidth: 1,
      color: '#EEEEEE',
      startMargin: 15,
      endMargin: 15
    })
  }

  @Builder
  WrongQuestionGroupItem(group: WrongQuestionGroup) {
    Column() {
      Row() {
        Text('📅')
          .fontSize(24)

        Text(this.formatDateDisplay(group.date))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ left: 10 })

        Text(`(${group.date})`)
          .fontSize(14)
          .fontColor('#999999')
          .margin({ left: 5 })

        Blank()

        Text(`${group.questions.length}题`)
          .fontSize(16)
          .fontColor('#FF6B6B')
          .fontWeight(FontWeight.Bold)

        Text(this.expandedGroups.has(group.date) ? '▼' : '▶')
          .fontSize(16)
          .fontColor('#999999')
          .margin({ left: 10 })
      }
      .width('100%')
      .padding(15)
      .backgroundColor('#FFFFFF')
      .borderRadius(15)
      .onClick(() => {
        this.toggleGroup(group.date);
      })

      if (this.expandedGroups.has(group.date)) {
        Column() {
          ForEach(group.questions, (question: WrongQuestion, index: number) => {
            this.QuestionItem(question, index + 1)
          })

          Row() {
            Button() {
              Text('再练一次')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
            }
            .backgroundColor('#4ECDC4')
            .borderRadius(20)
            .height(40)
            .layoutWeight(1)
            .onClick(() => {
              this.startPractice(group);
            })

            Button() {
              Text('清空此组')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
            }
            .backgroundColor('#E74C3C')
            .borderRadius(20)
            .height(40)
            .layoutWeight(1)
            .margin({ left: 10 })
            .onClick(() => {
              this.clearGroup(group.date);
            })
          }
          .width('100%')
          .margin({ top: 15 })
        }
        .width('100%')
        .padding(15)
        .backgroundColor('#FFFFFF')
        .borderRadius(15)
        .margin({ top: 5 })
      }
    }
    .width('100%')
    .margin({ bottom: 10 })
  }

  @Builder
  QuestionItem(question: WrongQuestion, index: number) {
    Row() {
      Text(`${index}.`)
        .fontSize(16)
        .fontColor('#666666')
        .width(30)

      Text(`${question.num1} ${question.operator} ${question.num2} = ?`)
        .fontSize(18)
        .fontColor('#333333')
        .layoutWeight(1)

      Text(`答案: ${question.answer}`)
        .fontSize(16)
        .fontColor('#2ECC71')
        .fontWeight(FontWeight.Bold)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .border({
      width: { bottom: 1 },
      color: '#F0F0F0'
    })
  }
}

interface WrongBookParams {
  isWrongBookPractice: boolean;
  wrongQuestions: WrongQuestion[];
  wrongBookDate: string;
}
