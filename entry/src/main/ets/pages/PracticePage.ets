import { router } from '@kit.ArkUI';
import { Question, generateQuestions, WrongQuestion, getTodayDate } from '../common/models/Question';
import { storageUtil } from '../common/utils/StorageUtil';

interface RouterParams {
  questionCount?: number;
  isWrongBookPractice?: boolean;
  wrongQuestions?: WrongQuestion[];
  wrongBookDate?: string;
}

@Entry
@Component
struct PracticePage {
  @State questions: Question[] = [];
  @State currentIndex: number = 0;
  @State userAnswer: string = '';
  @State showResult: boolean = false;
  @State isCorrect: boolean = false;
  @State correctCount: number = 0;
  @State wrongCount: number = 0;
  @State isFinished: boolean = false;
  @State isWrongBookPractice: boolean = false;
  @State wrongBookDate: string = '';
  @State originalWrongQuestions: WrongQuestion[] = [];
  @State remainingWrongQuestions: WrongQuestion[] = [];
  private questionCount: number = 10;

  aboutToAppear(): void {
    const params = router.getParams() as RouterParams;
    if (params) {
      if (params.isWrongBookPractice && params.wrongQuestions) {
        this.isWrongBookPractice = true;
        this.wrongBookDate = params.wrongBookDate || '';
        this.originalWrongQuestions = [...params.wrongQuestions];
        this.questions = params.wrongQuestions.map(wq => ({
          id: wq.id,
          num1: wq.num1,
          num2: wq.num2,
          operator: wq.operator,
          answer: wq.answer
        }));
        this.questionCount = this.questions.length;
      } else {
        this.questionCount = params.questionCount || 10;
        this.questions = generateQuestions(this.questionCount);
      }
    }
  }

  getCurrentQuestion(): Question {
    return this.questions[this.currentIndex];
  }

  checkAnswer(): void {
    const current = this.getCurrentQuestion();
    const answer = parseInt(this.userAnswer);
    current.userAnswer = answer;
    current.isCorrect = answer === current.answer;
    this.isCorrect = current.isCorrect;
    this.showResult = true;

    if (this.isCorrect) {
      this.correctCount++;
    } else {
      this.wrongCount++;
      if (!this.isWrongBookPractice) {
        this.saveWrongQuestion(current);
      }
    }
  }

  async saveWrongQuestion(question: Question): Promise<void> {
    const wrongQuestion: WrongQuestion = {
      ...question,
      date: getTodayDate(),
      timestamp: Date.now()
    };
    await storageUtil.addWrongQuestion(wrongQuestion);
  }

  nextQuestion(): void {
    if (this.currentIndex < this.questions.length - 1) {
      if (!this.isCorrect && this.isWrongBookPractice) {
        const wrongQ = this.originalWrongQuestions.find(w => w.id === this.getCurrentQuestion().id);
        if (wrongQ) {
          this.remainingWrongQuestions.push(wrongQ);
        }
      }
      this.currentIndex++;
      this.userAnswer = '';
      this.showResult = false;
      this.isCorrect = false;
    } else {
      if (!this.isCorrect && this.isWrongBookPractice) {
        const wrongQ = this.originalWrongQuestions.find(w => w.id === this.getCurrentQuestion().id);
        if (wrongQ) {
          this.remainingWrongQuestions.push(wrongQ);
        }
      }
      this.isFinished = true;
      if (this.isWrongBookPractice && this.remainingWrongQuestions.length === 0) {
        storageUtil.removeWrongQuestions(this.wrongBookDate);
      } else if (this.isWrongBookPractice) {
        storageUtil.updateWrongQuestions(this.wrongBookDate, this.remainingWrongQuestions);
      }
    }
  }

  build() {
    Column() {
      if (!this.isFinished) {
        this.PracticeSection()
      } else {
        this.ResultSection()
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
  PracticeSection() {
    Column() {
      this.ProgressBar()
      this.QuestionCard()
      this.AnswerSection()
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  ProgressBar() {
    Column() {
      Row() {
        Text(`第 ${this.currentIndex + 1} / ${this.questions.length} 题`)
          .fontSize(16)
          .fontColor('#666666')

        Text(`正确: ${this.correctCount}`)
          .fontSize(16)
          .fontColor('#2ECC71')
          .margin({ left: 20 })
      }
      .width('90%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 20 })

      Progress({
        value: this.currentIndex + 1,
        total: this.questions.length,
        type: ProgressType.Linear
      })
        .width('90%')
        .height(10)
        .color('#FF6B6B')
        .backgroundColor('#FFE0E0')
        .borderRadius(5)
        .margin({ top: 10 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  QuestionCard() {
    Column() {
      Text(this.isWrongBookPractice ? '📝 错题练习' : '🎯 计算练习')
        .fontSize(18)
        .fontColor('#4ECDC4')
        .margin({ bottom: 20 })

      Row() {
        Text(`${this.getCurrentQuestion().num1}`)
          .fontSize(60)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Text(this.getCurrentQuestion().operator)
          .fontSize(50)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF6B6B')
          .margin({ left: 20, right: 20 })

        Text(`${this.getCurrentQuestion().num2}`)
          .fontSize(60)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Text('=')
          .fontSize(50)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4ECDC4')
          .margin({ left: 20 })

        Text('?')
          .fontSize(60)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFE66D')
          .margin({ left: 10 })
      }
      .justifyContent(FlexAlign.Center)
      .padding(30)

      if (this.showResult) {
        this.ResultDisplay()
      }
    }
    .width('90%')
    .backgroundColor('#FFFFFF')
    .borderRadius(30)
    .shadow({
      radius: 20,
      color: '#00000015',
      offsetX: 0,
      offsetY: 10
    })
    .margin({ top: 30 })
    .padding(30)
  }

  @Builder
  ResultDisplay() {
    Column() {
      if (this.isCorrect) {
        Text('🎉 太棒了！回答正确！')
          .fontSize(24)
          .fontColor('#2ECC71')
          .fontWeight(FontWeight.Bold)
      } else {
        Column() {
          Text('😢 再想想哦~')
            .fontSize(20)
            .fontColor('#E74C3C')
            .fontWeight(FontWeight.Bold)

          Row() {
            Text('正确答案: ')
              .fontSize(18)
              .fontColor('#666666')
            Text(`${this.getCurrentQuestion().answer}`)
              .fontSize(24)
              .fontColor('#2ECC71')
              .fontWeight(FontWeight.Bold)
          }
          .margin({ top: 10 })
        }
      }
    }
    .margin({ top: 20 })
    .padding(15)
    .width('100%')
    .backgroundColor(this.isCorrect ? '#E8F8E8' : '#FFE8E8')
    .borderRadius(15)
  }

  @Builder
  AnswerSection() {
    Column() {
      TextInput({ placeholder: '请输入答案' })
        .width('80%')
        .height(60)
        .fontSize(28)
        .textAlign(TextAlign.Center)
        .type(InputType.Number)
        .backgroundColor('#FFFFFF')
        .borderRadius(30)
        .border({
          width: 3,
          color: '#FF6B6B'
        })
        .enabled(!this.showResult)
        .onChange((value: string) => {
          this.userAnswer = value;
        })

      if (!this.showResult) {
        Button() {
          Text('提交答案')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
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
        .margin({ top: 20 })
        .enabled(this.userAnswer.length > 0)
        .opacity(this.userAnswer.length > 0 ? 1 : 0.5)
        .onClick(() => {
          this.checkAnswer();
        })
      } else {
        Button() {
          Text(this.currentIndex < this.questions.length - 1 ? '下一题 ➡️' : '查看结果 📊')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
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
          this.nextQuestion();
        })
      }
    }
    .width('100%')
    .margin({ top: 30 })
  }

  @Builder
  ResultSection() {
    Column() {
      Text(this.correctCount === this.questions.length ? '🏆' : '💪')
        .fontSize(80)
        .margin({ bottom: 20 })

      Text(this.correctCount === this.questions.length ? '太棒了！全部答对！' : '继续努力！')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.correctCount === this.questions.length ? '#2ECC71' : '#FF6B6B')

      Column() {
        Row() {
          this.StatItem('📊', '总题数', `${this.questions.length}`)
          this.StatItem('✅', '正确', `${this.correctCount}`, '#2ECC71')
          this.StatItem('❌', '错误', `${this.wrongCount}`, '#E74C3C')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceEvenly)

        Row() {
          Text('正确率: ')
            .fontSize(20)
            .fontColor('#666666')
          Text(`${Math.round((this.correctCount / this.questions.length) * 100)}%`)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B6B')
        }
        .margin({ top: 20 })
      }
      .width('90%')
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .padding(20)
      .margin({ top: 30 })

      Button() {
        Text('返回首页')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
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
      .margin({ top: 40 })
      .onClick(() => {
        router.back();
      })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  StatItem(icon: string, label: string, value: string, color: string = '#333333') {
    Column() {
      Text(icon)
        .fontSize(30)
      Text(label)
        .fontSize(14)
        .fontColor('#666666')
        .margin({ top: 5 })
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .margin({ top: 5 })
    }
    .padding(10)
  }
}
