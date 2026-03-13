// 题目类型
export enum OperationType {
    ADD = '+',
    SUBTRACT = '-',
    MULTIPLY = '×',
    DIVIDE = '÷'
}

// 题目数据结构
export class Question {
    id: number;
    num1: number;
    num2: number;
    operation: OperationType;
    answer: number;
    userAnswer?: number;
    isCorrect?: boolean;
    timestamp: number;

    constructor(id: number, num1: number, num2: number, operation: OperationType) {
        this.id = id;
        this.num1 = num1;
        this.num2 = num2;
        this.operation = operation;
        this.answer = this.calculateAnswer();
        this.timestamp = Date.now();
    }

    private calculateAnswer(): number {
        switch (this.operation) {
            case OperationType.ADD:
                return this.num1 + this.num2;
            case OperationType.SUBTRACT:
                return this.num1 - this.num2;
            case OperationType.MULTIPLY:
                return this.num1 * this.num2;
            case OperationType.DIVIDE:
                return Math.floor(this.num1 / this.num2);
            default:
                return 0;
        }
    }

    getQuestionText(): string {
        return `${this.num1} ${this.operation} ${this.num2} = ?`;
    }

    checkAnswer(userAnswer: number): boolean {
        this.userAnswer = userAnswer;
        this.isCorrect = userAnswer === this.answer;
        return this.isCorrect;
    }
}

// 错题本条目（按日期分组）
export class WrongBookGroup {
    date: string;
    questions: Question[];
    isCleared: boolean;

    constructor(date: string) {
        this.date = date;
        this.questions = [];
        this.isCleared = false;
    }
}

// 练习配置
export class PracticeConfig {
    questionCount: number = 20;
    includeAdd: boolean = true;
    includeSubtract: boolean = true;
    includeMultiply: boolean = false;
    includeDivide: boolean = false;
    maxNumber: number = 20;
}

// 练习结果
export class PracticeResult {
    totalCount: number = 0;
    correctCount: number = 0;
    wrongCount: number = 0;
    questions: Question[] = [];
    startTime: number = Date.now();
    endTime: number = 0;

    getAccuracy(): number {
        if (this.totalCount === 0) return 0;
        return Math.round((this.correctCount / this.totalCount) * 100);
    }

    getDuration(): number {
        if (this.endTime === 0) return 0;
        return Math.floor((this.endTime - this.startTime) / 1000);
    }
}
