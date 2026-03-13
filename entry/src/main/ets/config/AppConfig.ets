// 应用环境配置
export enum Environment {
  DEV = 'dev',
  UAT = 'uat',
  PRD = 'prd'
}

// 当前环境，可在此切换
const CURRENT_ENV: Environment = Environment.DEV;

// 各环境配置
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

// 配置类型定义
export interface AppConfigType {
  env: string;
  envName: string;
  showDebugInfo: boolean;
  maxQuestions: number;
  enableSound: boolean;
  apiBaseUrl: string;
  appName: string;
}

// 获取当前环境配置
export function getConfig(): AppConfigType {
  return CONFIG_MAP[CURRENT_ENV];
}

// 获取当前环境
export function getCurrentEnv(): Environment {
  return CURRENT_ENV;
}

// 是否为生产环境
export function isProduction(): boolean {
  return CURRENT_ENV === Environment.PRD;
}

// 是否为测试环境
export function isUat(): boolean {
  return CURRENT_ENV === Environment.UAT;
}

// 是否为开发环境
export function isDev(): boolean {
  return CURRENT_ENV === Environment.DEV;
}
