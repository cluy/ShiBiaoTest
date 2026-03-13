import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { Question, OperationType, PracticeResult } from '../model/QuestionModel';
import { QuestionGenerator } from '../utils/QuestionGenerator';
import { StorageUtil } from '../utils/StorageUtil';

@Entry
@Component
struct Practice {
  @State questions: Question[] = [];
  @State currentIndex: number = 0;
  @State userAnswer: string = '';
  @State showResult: boolean = false;
  @State isCorrect: boolean = false;
  @State practiceResult: PracticeResult = new PracticeResult();
  @State isPracticeComplete: boolean = false;
  @State showExitConfirm: boolean = false;

  private questionCount: number = 20;
  private generator: QuestionGenerator = QuestionGenerator.getInstance();

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    if (params) {
      this.questionCount = params['questionCount'] as number || 20;
      const operations: OperationType[] = [];
      if (params['includeAdd']) operations.push(OperationType.ADD);
      if (params['includeSubtract']) operations.push(OperationType.SUBTRACT);
      if (params['includeMultiply']) operations.push(OperationType.MULTIPLY);
      if (params['includeDivide']) operations.push(OperationType.DIVIDE);

      if (operations.length === 0) {
        operations.push(OperationType.ADD);
      }

      this.questions = this.generator.generateQuestions(this.questionCount, operations, 20);
      this.practiceResult.totalCount = this.questionCount;
    }

    // 初始化存储
    StorageUtil.getInstance().init(getContext(this));
  }

  build() {
    Stack() {
      Column() {
        // 顶部进度栏
        this.TopBar()

        if (this.isPracticeComplete) {
          // 练习完成页面
          this.CompleteView()
        } else {
          // 练习页面
          this.QuestionView()
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFF9E6')

      // 退出确认弹窗
      if (this.showExitConfirm) {
        this.ExitConfirmDialog()
      }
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
        if (!this.isPracticeComplete) {
          this.showExitConfirm = true;
        } else {
          router.back();
        }
      })

      if (!this.isPracticeComplete) {
        // 进度条
        Column() {
          Row() {
            Text(`第 ${this.currentIndex + 1} / ${this.questionCount} 题`)
              .fontSize(16)
              .fontColor('#666666')
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)

          Progress({
            value: this.currentIndex + 1,
            total: this.questionCount,
            type: ProgressType.Linear
          })
            .width('100%')
            .height(8)
            .color('#6BCB77')
            .backgroundColor('#E0E0E0')
            .margin({ top: 8 })
        }
        .layoutWeight(1)
        .margin({ left: 15, right: 15 })
      } else {
        Blank()
          .layoutWeight(1)
      }

      // 占位保持对称
      Blank()
        .width(50)
    }
    .width('100%')
    .height(80)
    .padding({ left: 20, right: 20 })
    .backgroundColor('#FFFFFF')
  }

  @Builder
  QuestionView() {
    Column() {
      if (this.questions.length > 0 && this.currentIndex < this.questions.length) {
        // 题目卡片
        Column() {
          Text('🤔')
            .fontSize(50)
            .margin({ bottom: 20 })

          Text(this.questions[this.currentIndex].getQuestionText())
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
        .margin({ top: 40, bottom: 30 })

        // 答案输入区域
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

        // 提交按钮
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
  CompleteView() {
    Column() {
      // 结果动画
      Text(this.practiceResult.getAccuracy() >= 80 ? '🎉' : '👍')
        .fontSize(80)
        .margin({ top: 40, bottom: 20 })

      Text('练习完成！')
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 30 })

      // 成绩卡片
      Column() {
        Row() {
          Column() {
            Text('正确')
              .fontSize(16)
              .fontColor('#666666')
            Text(`${this.practiceResult.correctCount}`)
              .fontSize(36)
              .fontWeight(FontWeight.Bold)
              .fontColor('#6BCB77')
          }
          .layoutWeight(1)

          Divider()
            .vertical(true)
            .height(60)
            .color('#E0E0E0')

          Column() {
            Text('错误')
              .fontSize(16)
              .fontColor('#666666')
            Text(`${this.practiceResult.wrongCount}`)
              .fontSize(36)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B6B')
          }
          .layoutWeight(1)

          Divider()
            .vertical(true)
            .height(60)
            .color('#E0E0E0')

          Column() {
            Text('正确率')
              .fontSize(16)
              .fontColor('#666666')
            Text(`${this.practiceResult.getAccuracy()}%`)
              .fontSize(36)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF8C42')
          }
          .layoutWeight(1)
        }
        .width('100%')
        .padding(20)
      }
      .width('90%')
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .shadow({
        radius: 10,
        color: 'rgba(0,0,0,0.1)',
        offsetX: 0,
        offsetY: 5
      })
      .margin({ bottom: 30 })

      // 用时显示
      Text(`⏱️ 用时: ${this.formatTime(this.practiceResult.getDuration())}`)
        .fontSize(18)
        .fontColor('#666666')
        .margin({ bottom: 40 })

      // 按钮组
      Column() {
        Button() {
          Text('🔄 再练一次')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
        }
        .width('80%')
        .height(55)
        .backgroundColor('#6BCB77')
        .borderRadius(27)
        .margin({ bottom: 15 })
        .onClick(() => {
          this.restartPractice();
        })

        Button() {
          Text('🏠 返回首页')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4D96FF')
        }
        .width('80%')
        .height(55)
        .backgroundColor('#FFFFFF')
        .border({ width: 2, color: '#4D96FF' })
        .borderRadius(27)
        .onClick(() => {
          router.back();
        })
      }
      .width('100%')

      Blank()
    }
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  ExitConfirmDialog() {
    Column() {
      Column() {
        Text('🤔')
          .fontSize(50)
          .margin({ bottom: 15 })

        Text('确定要退出吗？')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ bottom: 10 })

        Text('当前进度将不会保存哦')
          .fontSize(16)
          .fontColor('#999999')
          .margin({ bottom: 25 })

        Row() {
          Button() {
            Text('继续练习')
              .fontSize(18)
              .fontColor('#666666')
          }
          .width(120)
          .height(45)
          .backgroundColor('#F5F5F5')
          .borderRadius(22)
          .onClick(() => {
            this.showExitConfirm = false;
          })

          Button() {
            Text('退出')
              .fontSize(18)
              .fontColor('#FFFFFF')
          }
          .width(120)
          .height(45)
          .backgroundColor('#FF6B6B')
          .borderRadius(22)
          .onClick(() => {
            router.back();
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceEvenly)
      }
      .width('80%')
      .padding(30)
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.5)')
    .justifyContent(FlexAlign.Center)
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
    const currentQuestion = this.questions[this.currentIndex];
    const answer = parseInt(this.userAnswer);
    const correct = currentQuestion.checkAnswer(answer);

    this.isCorrect = correct;
    this.showResult = true;

    if (correct) {
      this.practiceResult.correctCount++;
      promptAction.showToast({
        message: '🎉 答对啦！',
        duration: 1000
      });
    } else {
      this.practiceResult.wrongCount++;
      // 保存到错题本
      await StorageUtil.getInstance().addWrongQuestion(currentQuestion);
      promptAction.showToast({
        message: `💪 答案是 ${currentQuestion.answer}，继续加油！`,
        duration: 2000
      });
    }

    this.practiceResult.questions.push(currentQuestion);

    // 延迟进入下一题
    setTimeout(() => {
      this.userAnswer = '';
      this.showResult = false;

      if (this.currentIndex < this.questions.length - 1) {
        this.currentIndex++;
      } else {
        this.completePractice();
      }
    }, 1500);
  }

  completePractice() {
    this.practiceResult.endTime = Date.now();
    this.isPracticeComplete = true;
  }

  restartPractice() {
    this.currentIndex = 0;
    this.userAnswer = '';
    this.showResult = false;
    this.isPracticeComplete = false;
    this.practiceResult = new PracticeResult();
    this.practiceResult.totalCount = this.questionCount;

    // 重新生成题目
    const params = router.getParams() as Record<string, Object>;
    if (params) {
      const operations: OperationType[] = [];
      if (params['includeAdd']) operations.push(OperationType.ADD);
      if (params['includeSubtract']) operations.push(OperationType.SUBTRACT);
      if (params['includeMultiply']) operations.push(OperationType.MULTIPLY);
      if (params['includeDivide']) operations.push(OperationType.DIVIDE);

      if (operations.length === 0) {
        operations.push(OperationType.ADD);
      }

      this.questions = this.generator.generateQuestions(this.questionCount, operations, 20);
    }
  }

  formatTime(seconds: number): string {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins}分${secs}秒`;
  }
}
