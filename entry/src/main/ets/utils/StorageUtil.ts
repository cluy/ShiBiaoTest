import preferences from '@ohos.data.preferences';
import { WrongBookGroup, Question } from '../model/QuestionModel';

const PREFERENCES_NAME = 'KidsMathPrefs';
const WRONG_BOOK_KEY = 'wrong_book';

export class StorageUtil {
    private static instance: StorageUtil;
    private pref: preferences.Preferences | null = null;

    static getInstance(): StorageUtil {
        if (!StorageUtil.instance) {
            StorageUtil.instance = new StorageUtil();
        }
        return StorageUtil.instance;
    }

    async init(context: Context): Promise<void> {
        this.pref = await preferences.getPreferences(context, PREFERENCES_NAME);
    }

    // 保存错题本
    async saveWrongBook(wrongBook: WrongBookGroup[]): Promise<void> {
        if (!this.pref) return;
        await this.pref.put(WRONG_BOOK_KEY, JSON.stringify(wrongBook));
        await this.pref.flush();
    }

    // 获取错题本
    async getWrongBook(): Promise<WrongBookGroup[]> {
        if (!this.pref) return [];
        const data = await this.pref.get(WRONG_BOOK_KEY, '[]');
        try {
            return JSON.parse(data as string);
        } catch (e) {
            return [];
        }
    }

    // 添加错题
    async addWrongQuestion(question: Question): Promise<void> {
        const wrongBook = await this.getWrongBook();
        const today = this.getTodayString();

        let group = wrongBook.find(g => g.date === today);
        if (!group) {
            group = new WrongBookGroup(today);
            wrongBook.unshift(group);
        }

        // 检查是否已存在相同题目
        const exists = group.questions.some(q =>
            q.num1 === question.num1 &&
            q.num2 === question.num2 &&
            q.operation === question.operation
        );

        if (!exists) {
            group.questions.push(question);
            await this.saveWrongBook(wrongBook);
        }
    }

    // 从错题本中移除答对的题目
    async removeCorrectQuestion(question: Question, date: string): Promise<void> {
        const wrongBook = await this.getWrongBook();
        const group = wrongBook.find(g => g.date === date);

        if (group) {
            group.questions = group.questions.filter(q =>
                !(q.num1 === question.num1 &&
                  q.num2 === question.num2 &&
                  q.operation === question.operation)
            );

            // 如果该组没有错题了，标记为已清空
            if (group.questions.length === 0) {
                group.isCleared = true;
            }

            await this.saveWrongBook(wrongBook);
        }
    }

    // 清理已清空的旧分组（保留最近30天）
    async cleanOldGroups(): Promise<void> {
        const wrongBook = await this.getWrongBook();
        const thirtyDaysAgo = new Date();
        thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

        const filtered = wrongBook.filter(group => {
            const groupDate = new Date(group.date);
            return groupDate > thirtyDaysAgo;
        });

        await this.saveWrongBook(filtered);
    }

    private getTodayString(): string {
        const now = new Date();
        return `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`;
    }
}
