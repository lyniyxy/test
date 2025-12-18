# 鸿蒙实验室管理系统

## 项目概述

这是一个基于HarmonyOS开发的实验室管理系统,采用ArkTS语言开发,支持教师端和学生端双角色切换。

## 功能特性

### 教师端功能
- **待办事项管理**: 创建、查看、更新个人待办事项
- **事务分发**: 向项目组批量分发任务
- **学生管理**: 添加、删除学生信息,查看学生详情
- **项目组管理**: 创建、编辑、删除项目组,管理组内成员
- **资产管理**: 添加、查看、编辑实验室资产信息

### 学生端功能
- **待办事项**: 查看个人待办事项
- **我的事务**: 查看教师分配的任务,更新任务状态

## 项目架构

遵循HarmonyOS ArkTS开发规范,采用分层架构:

\`\`\`
entry/src/main/ets/
├── common/                    # 公共模块
│   ├── constants/            # 常量定义
│   │   └── AppConstants.ets  # 应用常量
│   └── utils/                # 工具类
│       └── DateUtils.ets     # 日期工具
│
├── models/                   # 数据模型
│   ├── TaskModel.ets        # 任务模型
│   ├── StudentModel.ets     # 学生模型
│   └── AssetModel.ets       # 资产模型
│
├── services/                # 服务层
│   ├── data/
│   │   └── MockData.ets     # 模拟数据
│   ├── TaskService.ets      # 任务管理服务
│   ├── StudentService.ets   # 学生管理服务
│   └── AssetService.ets     # 资产管理服务
│
├── components/              # 可复用组件
│   └── base/
│       ├── CardComponent.ets   # 卡片组件
│       └── ModalComponent.ets  # 模态框组件
│
└── pages/                   # 页面
    ├── Index.ets           # 主入口页面
    ├── DashboardPage.ets   # 首页/待办事项
    ├── StudentsPage.ets    # 学生管理页面
    └── AssetsPage.ets      # 资产管理页面
\`\`\`

## 技术特点

### 1. 规范的代码结构
- 遵循HarmonyOS ArkTS开发规范
- PascalCase命名规范
- 清晰的模块划分

### 2. 单例模式服务层
所有服务类采用单例模式,确保数据一致性:
\`\`\`typescript
const taskService = TaskService.getInstance();
const studentService = StudentService.getInstance();
const assetService = AssetService.getInstance();
\`\`\`

### 3. 组件化设计
- CardComponent: 可复用卡片组件
- ModalComponent: 自定义对话框组件
- 支持@BuilderParam实现内容自定义

### 4. 响应式状态管理
使用@State装饰器实现响应式数据更新:
\`\`\`typescript
@State private tasks: TaskModel[] = [];
@State private currentRole: string = AppConstants.ROLE_TEACHER;
\`\`\`

## 开发指南

### 环境要求
- DevEco Studio 4.0+
- HarmonyOS SDK API 9+
- Node.js 14+

### 运行项目

1. 使用DevEco Studio打开项目
2. 配置签名信息
3. 连接设备或启动模拟器
4. 点击运行按钮

### 项目配置

主要配置文件:
- \`entry/build-profile.json5\`: 模块构建配置
- \`entry/src/main/module.json5\`: 模块配置清单
- \`entry/oh-package.json5\`: 依赖管理

## 核心功能实现

### 1. 角色切换
支持教师端和学生端动态切换,不同角色显示不同功能模块:
\`\`\`typescript
@State private currentRole: string = AppConstants.ROLE_TEACHER;

// 切换角色
this.currentRole = this.currentRole === AppConstants.ROLE_TEACHER ? 
  AppConstants.ROLE_STUDENT : AppConstants.ROLE_TEACHER;
\`\`\`

### 2. 数据管理
采用服务层模式管理数据,支持CRUD操作:
- 任务管理: TaskService
- 学生管理: StudentService  
- 资产管理: AssetService

### 3. 模态对话框
使用CustomDialog实现模态对话框,支持自定义内容和按钮:
\`\`\`typescript
private dialogController = new CustomDialogController({
  builder: ModalComponent({
    title: '标题',
    contentBuilder: () => { /* 内容 */ },
    footerBuilder: () => { /* 底部按钮 */ }
  }),
  autoCancel: true,
  alignment: DialogAlignment.Center
});
\`\`\`

## 数据模型

### TaskModel - 任务模型
\`\`\`typescript
interface TaskModel {
  id: string;
  title: string;
  owner: 'teacher' | 'student';
  due: string;
  status: TaskStatus;
  tag?: TaskTag;
}
\`\`\`

### StudentModel - 学生模型
\`\`\`typescript
interface StudentModel {
  id: string;
  name: string;
  mentor: string;
  grade: string;
  group: string;
}
\`\`\`

### AssetModel - 资产模型
\`\`\`typescript
interface AssetModel {
  id: string;
  name: string;
  price: string;
  purchasedAt: string;
  model?: string;
  purchaser?: string;
}
\`\`\`

## 后续优化建议

1. **数据持久化**: 集成关系型数据库(RDB)或首选项(Preferences)
2. **网络请求**: 使用@kit.NetworkKit实现后端API对接
3. **权限管理**: 添加用户登录和权限验证
4. **图片上传**: 集成相机和图片选择器功能
5. **性能优化**: 使用LazyForEach优化长列表渲染
6. **主题适配**: 支持深色模式和自定义主题

## 参考文档

- [HarmonyOS官方文档](https://developer.harmonyos.com/)
- [ArkTS开发规范](./HarmonyOS_ArkTS开发规范与最佳实践.md)
- [HarmonyOS手机应用开发指南](./HarmonyOS手机应用开发指南.pdf)

## 开发者

本项目基于网页原型转换而来,遵循HarmonyOS开发规范,采用最佳实践进行开发。

## 许可证

MIT License
