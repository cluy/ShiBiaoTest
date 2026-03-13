// PRD环境配置 - 将此文件内容复制到AppConfig.ets中切换环境
export enum Environment {
  DEV = 'dev',
  UAT = 'uat',
  PRD = 'prd'
}

const CURRENT_ENV: Environment = Environment.PRD;

const CONFIG_MAP: Record<Environment, AppConfigType> = {
  [Environment.DEV]: {
    env: '开发环境',
    envName: 'DEV',
    showDebugInfo: true,
    maxQuestions: 10,
    enableSound: false,
    apiBaseUrl: '',
    appName: '快乐算数-开发版'
  },
  [Environment.UAT]: {
    env: '测试环境',
    envName: 'UAT',
    showDebugInfo: true,
    maxQuestions: 100,
    enableSound: true,
    apiBaseUrl: '',
    appName: '快乐算数-测试版'
  },
  [Environment.PRD]: {
    env: '生产环境',
    envName: 'PRD',
    showDebugInfo: false,
    maxQuestions: 100,
    enableSound: true,
    apiBaseUrl: '',
    appName: '快乐算数'
  }
};

export interface AppConfigType {
  env: string;
  envName: string;
  showDebugInfo: boolean;
  maxQuestions: number;
  enableSound: boolean;
  apiBaseUrl: string;
  appName: string;
}

export function getConfig(): AppConfigType {
  return CONFIG_MAP[CURRENT_ENV];
}

export function getCurrentEnv(): Environment {
  return CURRENT_ENV;
}

export function isProduction(): boolean {
  return CURRENT_ENV === Environment.PRD;
}

export function isUat(): boolean {
  return CURRENT_ENV === Environment.UAT;
}

export function isDev(): boolean {
  return CURRENT_ENV === Environment.DEV;
}
