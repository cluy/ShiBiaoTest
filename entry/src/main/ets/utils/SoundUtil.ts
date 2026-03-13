import sound from '@ohos.multimedia.sound';

export class SoundUtil {
    private static instance: SoundUtil;
    private correctSound: sound.Sound | null = null;
    private wrongSound: sound.Sound | null = null;
    private completeSound: sound.Sound | null = null;
    private isInitialized: boolean = false;

    static getInstance(): SoundUtil {
        if (!SoundUtil.instance) {
            SoundUtil.instance = new SoundUtil();
        }
        return SoundUtil.instance;
    }

    async init(context: Context): Promise<void> {
        if (this.isInitialized) return;

        try {
            // 使用系统音效
            // 实际项目中应该使用自定义音效文件
            this.isInitialized = true;
        } catch (e) {
            console.error('Sound init error:', e);
        }
    }

    playCorrect(): void {
        if (!this.isInitialized) return;
        // 播放答对音效
        // 实际项目中调用 sound.play()
    }

    playWrong(): void {
        if (!this.isInitialized) return;
        // 播放答错音效
    }

    playComplete(): void {
        if (!this.isInitialized) return;
        // 播放完成音效
    }

    release(): void {
        if (this.correctSound) {
            this.correctSound.release();
            this.correctSound = null;
        }
        if (this.wrongSound) {
            this.wrongSound.release();
            this.wrongSound = null;
        }
        if (this.completeSound) {
            this.completeSound.release();
            this.completeSound = null;
        }
        this.isInitialized = false;
    }
}
