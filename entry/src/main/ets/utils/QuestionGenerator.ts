import { Question, OperationType } from '../model/QuestionModel';

export class QuestionGenerator {
    private static instance: QuestionGenerator;
    private questionIdCounter: number = 0;

    static getInstance(): QuestionGenerator {
        if (!QuestionGenerator.instance) {
            QuestionGenerator.instance = new QuestionGenerator();
        }
        return QuestionGenerator.instance;
    }

    // 生成随机题目
    generateQuestion(
        operations: OperationType[],
        maxNumber: number = 20
    ): Question {
        const operation = operations[Math.floor(Math.random() * operations.length)];
        let num1: number, num2: number;

        switch (operation) {
            case OperationType.ADD:
                num1 = this.getRandomNumber(1, maxNumber);
                num2 = this.getRandomNumber(1, maxNumber);
                break;
            case OperationType.SUBTRACT:
                num1 = this.getRandomNumber(1, maxNumber);
                num2 = this.getRandomNumber(1, num1);
                break;
            case OperationType.MULTIPLY:
                num1 = this.getRandomNumber(1, Math.min(9, maxNumber));
                num2 = this.getRandomNumber(1, Math.min(9, maxNumber));
                break;
            case OperationType.DIVIDE:
                num2 = this.getRandomNumber(1, Math.min(9, maxNumber));
                const answer = this.getRandomNumber(1, Math.min(9, maxNumber));
                num1 = num2 * answer;
                break;
            default:
                num1 = 1;
                num2 = 1;
        }

        this.questionIdCounter++;
        return new Question(this.questionIdCounter, num1, num2, operation);
    }

    // 批量生成题目
    generateQuestions(
        count: number,
        operations: OperationType[],
        maxNumber: number = 20
    ): Question[] {
        const questions: Question[] = [];
        for (let i = 0; i < count; i++) {
            questions.push(this.generateQuestion(operations, maxNumber));
        }
        return questions;
    }

    private getRandomNumber(min: number, max: number): number {
        return Math.floor(Math.random() * (max - min + 1)) + min;
    }
}
