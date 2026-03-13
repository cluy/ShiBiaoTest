import { preferences } from '@kit.ArkData';
import { WrongQuestion, WrongQuestionGroup } from '../models/Question';

const STORE_NAME = 'math_practice_store';
const WRONG_QUESTIONS_KEY = 'wrong_questions';

export class StorageUtil {
  private static instance: StorageUtil;
  private preferencesStore: preferences.Preferences | null = null;

  static getInstance(): StorageUtil {
    if (!StorageUtil.instance) {
      StorageUtil.instance = new StorageUtil();
    }
    return StorageUtil.instance;
  }

  async init(context: Context): Promise<void> {
    try {
      this.preferencesStore = await preferences.getPreferences(context, STORE_NAME);
    } catch (error) {
      console.error('Failed to init preferences:', error);
    }
  }

  async getWrongQuestions(): Promise<WrongQuestionGroup[]> {
    if (!this.preferencesStore) {
      return [];
    }

    try {
      const data = await this.preferencesStore.get(WRONG_QUESTIONS_KEY, '[]') as string;
      const questions: WrongQuestion[] = JSON.parse(data);
      return this.groupByDate(questions);
    } catch (error) {
      console.error('Failed to get wrong questions:', error);
      return [];
    }
  }

  async addWrongQuestion(question: WrongQuestion): Promise<void> {
    if (!this.preferencesStore) {
      return;
    }

    try {
      const data = await this.preferencesStore.get(WRONG_QUESTIONS_KEY, '[]') as string;
      const questions: WrongQuestion[] = JSON.parse(data);
      questions.push(question);
      await this.preferencesStore.put(WRONG_QUESTIONS_KEY, JSON.stringify(questions));
      await this.preferencesStore.flush();
    } catch (error) {
      console.error('Failed to add wrong question:', error);
    }
  }

  async removeWrongQuestions(date: string): Promise<void> {
    if (!this.preferencesStore) {
      return;
    }

    try {
      const data = await this.preferencesStore.get(WRONG_QUESTIONS_KEY, '[]') as string;
      const questions: WrongQuestion[] = JSON.parse(data);
      const filtered = questions.filter(q => q.date !== date);
      await this.preferencesStore.put(WRONG_QUESTIONS_KEY, JSON.stringify(filtered));
      await this.preferencesStore.flush();
    } catch (error) {
      console.error('Failed to remove wrong questions:', error);
    }
  }

  async updateWrongQuestions(date: string, remainingQuestions: WrongQuestion[]): Promise<void> {
    if (!this.preferencesStore) {
      return;
    }

    try {
      const data = await this.preferencesStore.get(WRONG_QUESTIONS_KEY, '[]') as string;
      const questions: WrongQuestion[] = JSON.parse(data);
      const filtered = questions.filter(q => q.date !== date);
      const updated = [...filtered, ...remainingQuestions];
      await this.preferencesStore.put(WRONG_QUESTIONS_KEY, JSON.stringify(updated));
      await this.preferencesStore.flush();
    } catch (error) {
      console.error('Failed to update wrong questions:', error);
    }
  }

  private groupByDate(questions: WrongQuestion[]): WrongQuestionGroup[] {
    const groups: Map<string, WrongQuestion[]> = new Map();

    questions.forEach(q => {
      const date = q.date;
      if (!groups.has(date)) {
        groups.set(date, []);
      }
      groups.get(date)!.push(q);
    });

    const result: WrongQuestionGroup[] = [];
    groups.forEach((qs, date) => {
      result.push({
        date,
        questions: qs.sort((a, b) => b.timestamp - a.timestamp)
      });
    });

    return result.sort((a, b) => b.date.localeCompare(a.date));
  }
}

export const storageUtil = StorageUtil.getInstance();
