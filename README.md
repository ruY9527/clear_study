# ClearStudy

ClearStudy 是一个基于 SwiftUI + SwiftData 的 iOS 考研学习规划应用，聚焦“科目录入、智能时长分配、书籍拆分、学习计划管理、进度统计”这条本地化备考流程。当前工程为纯本地应用，不依赖后端服务，适合在 Xcode 中直接运行和继续迭代。

## 技术栈

- Swift 5
- SwiftUI
- SwiftData
- AppStorage
- Xcode iOS App 工程

## 运行方式

1. 使用 Xcode 打开 `ClearStudy/ClearStudy.xcodeproj`
2. 选择 iOS Simulator 或真机
3. 直接 Build / Run

当前工程配置的 `IPHONEOS_DEPLOYMENT_TARGET` 为 `18.0`。

## 项目结构

```text
clear_study
├── ClearStudy
│   ├── ClearStudy.xcodeproj
│   └── ClearStudy
│       ├── Assets.xcassets
│       ├── Models
│       ├── Services
│       ├── Utils
│       ├── Views
│       ├── ClearStudyApp.swift
│       └── Info.plist
└── plans
    ├── iOS考研科目时间规划App开发文档.md
    └── subject_task1.md
```

## 模块说明

### 1. 应用入口与导航

- `ClearStudy/ClearStudy/ClearStudyApp.swift`
  - 初始化 `SwiftData ModelContainer`
  - 注册 `Subject`、`StudyPlan`、`Book` 三类模型
  - 在数据容器初始化失败时回退到内存模式
- `ClearStudy/ClearStudy/Views/MainTabView.swift`
  - 首次启动时进入 `OnboardingView`
  - 配置完成后进入四个主 Tab：科目管理、时间规划、进度统计、个人设置

### 2. 数据模型层

- `Models/Subject.swift`
  - 科目基础信息
  - 智能规划属性：分值、难度、基础水平、优先级、复习轮次
  - 规划结果：总时长、分阶段时长、每日推荐分钟数
- `Models/StudyPlan.swift`
  - 学习计划实体
  - 支持每日 / 每周 / 阶段性计划类型
- `Models/Book.swift`
  - 科目下的参考书或资料拆分
  - 支持优先级、学习状态、轮次参与、进度统计
- `Models/GlobalSettings.swift`
  - 全局备考参数
  - 包括备考类型、总学习时长、备考周期、可学习时段、周学习规则
- `Models/UserSettings.swift`
  - 用户设置项
  - 包括考研日期、提醒、深色模式、学习时段等本地偏好

### 3. 服务层

- `Services/PlanningService.swift`
  - 项目的智能规划核心
  - 根据科目权重、备考周期和复习轮次计算总时长与每日推荐时长
  - 支持短周期冲刺模式与单科预览
- `Services/PresetBooksService.swift`
  - 为常见考研科目提供预设书籍清单
  - 目前覆盖数学、英语、政治、408、法硕、教育学、心理学、医学等方向

### 4. 页面层

- `Views/OnboardingView.swift`
  - 首次启动三步配置引导
  - 采集备考类型、时长、考试日期、学习时段与周规则
- `Views/SubjectManagementView.swift`
  - 科目列表、置顶、删除
  - 作为进入书籍管理和科目编辑的主入口
- `Views/SubjectFormView.swift`
  - 新增 / 编辑科目
  - 支持科目代码联想、难度与基础设置、智能生成计划预览
- `Views/BookManagementView.swift`
  - 管理单个科目的书籍
  - 支持预设书籍导入、自定义书籍、顺序调整、进度维护
- `Views/TimePlanningView.swift`
  - 展示倒计时、当前轮次、每日智能分配与当天学习计划
  - 支持整体重新计算计划
- `Views/AddPlanView.swift`
  - 手动新增学习计划
  - 支持按上午 / 下午 / 晚上快速选择时间段
- `Views/ProgressStatisticsView.swift`
  - 展示备考倒计时、完成率、科目学习时长分布、近 7 天记录、轮次进度
- `Views/SettingsView.swift`
  - 管理考研日期、提醒、显示模式和本地数据清理

### 5. 工具层

- `Utils/DateExtensions.swift`
  - 日期格式化、周起止、当天判断等通用时间工具
- `Utils/ColorExtensions.swift`
  - 按难度、时间段等业务语义扩展颜色

### 6. 产品文档

- `plans/iOS考研科目时间规划App开发文档.md`
  - 整体产品背景、功能设计、页面规划
- `plans/subject_task1.md`
  - 科目智能规划模块的详细方案与算法规则说明

## 当前能力概览

- 支持首次启动备考配置
- 支持考研科目新增、编辑、删除、置顶
- 支持基于全局参数的智能学习时长测算
- 支持按科目拆分书籍与资料
- 支持手动添加学习计划
- 支持本地进度统计和倒计时展示
- 所有核心数据默认保存在本地

## 后续可扩展方向

- 本地通知提醒
- 数据导出 / 备份
- 更细粒度的任务打卡
- 图表与阶段进度的可视化增强
- 单元测试与 UI 测试补齐
