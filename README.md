# 快乐算数 - 学前儿童计算练习App

一款专为学前儿童设计的鸿蒙计算练习应用，界面童趣可爱，操作简单友好。

## 功能特点

### 1. 练习模式
- 可选择10/20/30/50/80/100道题目
- 支持加减乘除四种运算类型
- 大按钮数字键盘，方便小朋友操作
- 实时显示答题进度

### 2. 错题本
- 自动记录答错的题目
- 按日期分组显示
- 支持错题复习模式
- 答对后自动从错题本移除

### 3. 界面设计
- 温馨的暖色调配色
- 可爱的emoji图标
- 圆角卡片式设计
- 大字体清晰易读

## 技术架构

```
entry/src/main/ets/
├── entryability/       # 入口Ability
├── model/              # 数据模型
│   └── QuestionModel.ts
├── pages/              # 页面
│   ├── Index.ets       # 首页
│   ├── Practice.ets    # 练习页面
│   └── WrongBook.ets   # 错题本页面
└── utils/              # 工具类
    ├── QuestionGenerator.ts
    ├── StorageUtil.ts
    └── SoundUtil.ts
```

## 开发环境

- DevEco Studio 4.0+
- HarmonyOS SDK 9+
- ArkTS语言

## 安装运行

1. 使用DevEco Studio打开项目
2. 连接鸿蒙设备或启动模拟器
3. 点击运行按钮

## 使用说明

1. **开始练习**：在首页选择题量和运算类型，点击"开始练习"
2. **答题**：使用数字键盘输入答案，点击确认
3. **查看错题**：点击"错题本"查看历史错题
4. **复习错题**：在错题本中选择日期组，点击"去练习"

## 项目结构

```
ShiBiaoTest/
├── build-profile.json5     # 构建配置
├── entry/
│   ├── build-profile.json5
│   ├── src/main/
│   │   ├── ets/           # 源码
│   │   ├── resources/     # 资源文件
│   │   └── module.json5   # 模块配置
│   └── oh-package.json5
└── README.md
```
