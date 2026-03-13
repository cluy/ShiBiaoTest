import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { WrongBookGroup, Question } from '../model/QuestionModel';
import { StorageUtil } from '../utils/StorageUtil';

@Entry
@Component
struct WrongBook {
  @State wrongBookGroups: WrongBookGroup[] = [];
  @State selectedGroup: WrongBookGroup | null = null;
  @State isPracticing: boolean = false;
  @State currentQuestionIndex: number = 0;
  @State userAnswer: string = '';
  @State showResult: boolean = false;
  @State isCorrect: boolean = false;
  @State clearedGroups: string[] = [];

  async aboutToAppear() {
    await StorageUtil.getInstance().init(getContext(this));
    await this.loadWrongBook();
  }

  async loadWrongBook() {
    this.wrongBookGroups = await StorageUtil.getInstance().getWrongBook();
    // 过滤掉已清空且没有题目的分组
    this.wrongBookGroups = this.wrongBookGroups.filter(group =>
      group.questions.length > 0 || !group.isCleared
    );
  }

  build() {
    Stack() {
      Column() {
        // 顶部栏
        this.TopBar()

        if (this.isPracticing && this.selectedGroup) {
          // 错题练习模式
          this.PracticeView()
        } else {
          // 错题本列表
          this.WrongBookList()
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFF9E6')
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  TopBar() {
    Row() {
      Button() {
        Text('←')
          .fontSize(28)
          .fontColor('#666666')
      }
      .width(50)
      .height(50)
      .backgroundColor('#FFFFFF')
      .borderRadius(25)
      .onClick(() => {
        if (this.isPracticing) {
          this.isPracticing = false;
          this.selectedGroup = null;
          this.currentQuestionIndex = 0;
          this.userAnswer = '';
        } else {
          router.back();
        }
      })

      Text(this.isPracticing ? '错题练习' : '错题本')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Blank()
        .width(50)
    }
    .width('100%')
    .height(80)
    .padding({ left: 20, right: 20 })
    .backgroundColor('#FFFFFF')
  }

  @Builder
  WrongBookList() {
    Column() {
      if (this.wrongBookGroups.length === 0) {
        // 空状态
        Column() {
          Text('📚')
            .fontSize(80)
            .margin({ bottom: 20 })

          Text('错题本是空的')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .margin({ bottom: 10 })

          Text('太棒了！还没有错题哦~')
            .fontSize(16)
            .fontColor('#999999')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        // 错题分组列表
        List() {
          ForEach(this.wrongBookGroups, (group: WrongBookGroup, index: number) => {
            ListItem() {
              this.WrongBookGroupCard(group, index)
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .padding(15)
        .divider({ strokeWidth: 10, color: 'transparent' })
      }
    }
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  WrongBookGroupCard(group: WrongBookGroup, index: number) {
    Column() {
      Row() {
        Column() {
          Text(this.formatDate(group.date))
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          Text(`${group.questions.length} 道错题`)
            .fontSize(14)
            .fontColor('#666666')
            .margin({ top: 5 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        if (group.isCleared || group.questions.length === 0) {
          Text('✓ 已掌握')
            .fontSize(14)
            .fontColor('#6BCB77')
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .backgroundColor('#E8F5E9')
            .borderRadius(12)
        } else {
          Button() {
            Text('去练习')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
          }
          .width(80)
          .height(36)
          .backgroundColor('#4D96FF')
          .borderRadius(18)
          .onClick(() => {
            this.startPractice(group);
          })
        }
      }
      .width('100%')
      .padding(20)

      // 预览前3道错题
      if (group.questions.length > 0 && !group.isCleared) {
        Column() {
          ForEach(group.questions.slice(0, 3), (question: Question, qIndex: number) => {
            Text(`${question.num1} ${question.operation} ${question.num2} = ${question.answer}`)
              .fontSize(16)
              .fontColor('#666666')
              .margin({ top: qIndex > 0 ? 8 : 0 })
          })

          if (group.questions.length > 3) {
            Text(`...还有 ${group.questions.length - 3} 道题`)
              .fontSize(14)
              .fontColor('#999999')
              .margin({ top: 8 })
          }
        }
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 15 })
        .alignItems(HorizontalAlign.Start)
      }
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(15)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 3
    })
    .opacity(group.isCleared || group.questions.length === 0 ? 0.7 : 1)
  }

  @Builder
  PracticeView() {
    Column() {
      if (this.selectedGroup && this.currentQuestionIndex < this.selectedGroup.questions.length) {
        const currentQuestion = this.selectedGroup.questions[this.currentQuestionIndex];

        // 进度提示
        Row() {
          Text(`第 ${this.currentQuestionIndex + 1} / ${this.selectedGroup.questions.length} 题`)
            .fontSize(16)
            .fontColor('#666666')
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ top: 20, bottom: 20 })

        // 题目卡片
        Column() {
          Text('💪')
            .fontSize(50)
            .margin({ bottom: 20 })

          Text(`${currentQuestion.num1} ${currentQuestion.operation} ${currentQuestion.num2} = ?`)
            .fontSize(48)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
        }
        .width('90%')
        .padding(40)
        .backgroundColor('#FFFFFF')
        .borderRadius(20)
        .shadow({
          radius: 10,
          color: 'rgba(0,0,0,0.1)',
          offsetX: 0,
          offsetY: 5
        })
        .margin({ bottom: 30 })

        // 答案输入
        Column() {
          Text('你的答案是：')
            .fontSize(18)
            .fontColor('#666666')
            .margin({ bottom: 15 })

          Text(this.userAnswer || '?')
            .fontSize(60)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.userAnswer ? '#FF8C42' : '#CCCCCC')
            .width(150)
            .height(100)
            .textAlign(TextAlign.Center)
            .backgroundColor('#F5F5F5')
            .borderRadius(15)
        }
        .margin({ bottom: 30 })

        // 数字键盘
        this.NumberKeyboard()

        // 确认按钮
        Button() {
          Text('✓ 确认答案')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
        }
        .width('80%')
        .height(55)
        .backgroundColor(this.userAnswer ? '#6BCB77' : '#CCCCCC')
        .borderRadius(27)
        .margin({ top: 20 })
        .enabled(this.userAnswer.length > 0)
        .onClick(() => {
          this.checkAnswer();
        })
      } else if (this.selectedGroup) {
        // 该组错题已完成
        this.GroupCompleteView()
      }
    }
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  NumberKeyboard() {
    Grid() {
      ForEach(['1', '2', '3', '4', '5', '6', '7', '8', '9', 'C', '0', '←'], (num: string) => {
        GridItem() {
          Button() {
            Text(num)
              .fontSize(num === 'C' ? 20 : 28)
              .fontWeight(FontWeight.Bold)
              .fontColor(num === 'C' ? '#FF6B6B' : '#333333')
          }
          .width(70)
          .height(70)
          .backgroundColor('#FFFFFF')
          .borderRadius(35)
          .shadow({
            radius: 5,
            color: 'rgba(0,0,0,0.1)',
            offsetX: 0,
            offsetY: 3
          })
          .onClick(() => {
            this.onKeyPress(num);
          })
        }
      })
    }
    .columnsTemplate('1fr 1fr 1fr')
    .rowsTemplate('1fr 1fr 1fr 1fr')
    .columnsGap(15)
    .rowsGap(15)
    .width(250)
    .height(320)
  }

  @Builder
  GroupCompleteView() {
    Column() {
      Text('🎉')
        .fontSize(100)
        .margin({ top: 60, bottom: 20 })

      Text('太棒了！')
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 10 })

      Text('这组错题全部答对了！')
        .fontSize(20)
        .fontColor('#666666')
        .margin({ bottom: 10 })

      Text('错题本已清空~')
        .fontSize(18)
        .fontColor('#6BCB77')
        .margin({ bottom: 40 })

      Button() {
        Text('返回错题本')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width('70%')
      .height(55)
      .backgroundColor('#6BCB77')
      .borderRadius(27)
      .onClick(() => {
        this.isPracticing = false;
        this.selectedGroup = null;
        this.currentQuestionIndex = 0;
        this.userAnswer = '';
        this.loadWrongBook();
      })

      Blank()
    }
    .width('100%')
    .layoutWeight(1)
  }

  startPractice(group: WrongBookGroup) {
    this.selectedGroup = group;
    this.isPracticing = true;
    this.currentQuestionIndex = 0;
    this.userAnswer = '';
  }

  onKeyPress(key: string) {
    if (key === 'C') {
      this.userAnswer = '';
    } else if (key === '←') {
      this.userAnswer = this.userAnswer.slice(0, -1);
    } else {
      if (this.userAnswer.length < 3) {
        this.userAnswer += key;
      }
    }
  }

  async checkAnswer() {
    if (!this.selectedGroup) return;

    const currentQuestion = this.selectedGroup.questions[this.currentQuestionIndex];
    const answer = parseInt(this.userAnswer);
    const correct = answer === currentQuestion.answer;

    this.isCorrect = correct;
    this.showResult = true;

    if (correct) {
      // 答对了，从错题本移除
      await StorageUtil.getInstance().removeCorrectQuestion(
        currentQuestion,
        this.selectedGroup.date
      );

      promptAction.showToast({
        message: '🎉 答对啦！已移出错题本',
        duration: 1500
      });
    } else {
      promptAction.showToast({
        message: `💪 答案是 ${currentQuestion.answer}，继续加油！`,
        duration: 2000
      });
    }

    // 延迟进入下一题
    setTimeout(() => {
      this.userAnswer = '';
      this.showResult = false;

      if (this.selectedGroup && this.currentQuestionIndex < this.selectedGroup.questions.length - 1) {
        this.currentQuestionIndex++;
      } else {
        // 该组完成，刷新数据
        this.loadWrongBook();
      }
    }, 1500);
  }

  formatDate(dateStr: string): string {
    const date = new Date(dateStr);
    const today = new Date();
    const yesterday = new Date(today);
    yesterday.setDate(yesterday.getDate() - 1);

    if (dateStr === this.formatDateString(today)) {
      return '今天';
    } else if (dateStr === this.formatDateString(yesterday)) {
      return '昨天';
    } else {
      return `${date.getMonth() + 1}月${date.getDate()}日`;
    }
  }

  formatDateString(date: Date): string {
    return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
  }
}
