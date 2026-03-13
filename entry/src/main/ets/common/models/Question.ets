export interface Question {
  id: string;
  num1: number;
  num2: number;
  operator: '+' | '-';
  answer: number;
  userAnswer?: number;
  isCorrect?: boolean;
}

export interface WrongQuestion extends Question {
  date: string;
  timestamp: number;
}

export interface WrongQuestionGroup {
  date: string;
  questions: WrongQuestion[];
}

export interface PracticeResult {
  totalQuestions: number;
  correctCount: number;
  wrongCount: number;
  questions: Question[];
}

export function generateQuestion(): Question {
  const operators: ('+' | '-')[] = ['+', '-'];
  const operator = operators[Math.floor(Math.random() * 2)];
  let num1: number;
  let num2: number;
  let answer: number;

  if (operator === '+') {
    num1 = Math.floor(Math.random() * 20) + 1;
    num2 = Math.floor(Math.random() * 20) + 1;
    answer = num1 + num2;
  } else {
    num1 = Math.floor(Math.random() * 20) + 10;
    num2 = Math.floor(Math.random() * num1);
    answer = num1 - num2;
  }

  return {
    id: `${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
    num1,
    num2,
    operator,
    answer
  };
}

export function generateQuestions(count: number): Question[] {
  const questions: Question[] = [];
  for (let i = 0; i < count; i++) {
    questions.push(generateQuestion());
  }
  return questions;
}

export function formatDate(timestamp: number): string {
  const date = new Date(timestamp);
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
}

export function getTodayDate(): string {
  return formatDate(Date.now());
}
