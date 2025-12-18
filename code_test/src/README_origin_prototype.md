# 实验室管理系统 Web 原型（`src/origin`）复刻要点

本说明帮助开发者将 React + Tailwind 的网页原型 1:1 迁移到手机端（如 ArkTS）。重点描述页面结构、交互流程、数据流和 UI 约定。

## 技术栈与运行
- 前端：React + Vite + TypeScript + TailwindCSS。
- 数据：全部使用 `src/origin/data/mock.ts` 的假数据，前端内存管理，无后端。
- 运行：在仓库根目录执行 `npm install && npm run dev`，默认端口 5173。

## 目录结构（`src/origin`）
- `App.tsx` / `main.tsx`：入口，封装 Layout，处理角色与路由。
- `layout/`：`Layout.tsx`（页面容器，顶部栏 + 圆角卡片包裹 + 底部导航）、`Topbar.tsx`（角色切换）、`BottomNav.tsx`（移动端底部导航）。
- `components/`：`Card.tsx`（统一卡片头/描述/右上角操作）、`Modal.tsx`（弹窗）、`WeeklyCalendar.tsx`（周历，可只读/可编辑）、`ImageUpload.tsx`、`ImageDisplay.tsx`。
- `pages/`：`Dashboard.tsx`、`Students.tsx`、`Assets.tsx`、`StudentView.tsx`、`StudentAssets.tsx`。
- `hooks/`：`useTasks`（全局任务同步与排序）、`useStudents`、`useGroups`（项目组管理与成员维护）、`useAssets`。

## 角色与导航
- 角色：Teacher / Student，在顶部栏切换；切换后重置到首页。
- 底部导航（移动优先）：Teacher 可见 `首页/学生/资产`；Student 可见 `首页/资产/空闲时间`。
- 页面包裹：所有页面置于圆角白底卡片容器内，页面底部预留导航空间（`pb-20`）。

## 核心 UI 组件约定
- `Card`：标题、描述、右上角 action 区域 + 内容区，统一圆角、边框、阴影、留白。  
  ```10:23:src/origin/components/Card.tsx
  const Card: React.FC<CardProps> = ({ title, description, action, children }) => {
    return (
      <section className="rounded-2xl border border-slate-200 bg-white p-4 shadow-sm">
        {(title || action) && (
          <div className="mb-3 flex items-start justify-between gap-3">
  ```
- `Modal`：居中弹窗，标题 + 关闭按钮 + 内容 + 可选 footer；`open=false` 时不渲染。  
  ```15:28:src/origin/components/Modal.tsx
  return (
    <div className="fixed inset-0 z-30 flex items-center justify-center bg-slate-900/40 px-4">
      <div className="w-full max-w-xl rounded-2xl bg-white p-6 shadow-2xl">
  ```
- `WeeklyCalendar`：展示/编辑一周时间段，教师端学生详情为只读，学生端“设置我的空闲时间”为可编辑。
- `ImageUpload` / `ImageDisplay`：教师端资产可上传发票/实物图；学生端只读显示，缺省文案“未设置/暂无图片”。
- `BottomNav`：固定底部，支持激活态高亮与底部条。  
  ```17:36:src/origin/layout/BottomNav.tsx
  <nav className="fixed bottom-0 left-0 right-0 ...">
    ...
    {isActive && <div className="h-1 w-8 rounded-full bg-blue-600" />}
  ```

## 页面与交互要点

### 1) Dashboard（教师/学生共用）
- 今日待办事项：按状态排序（进行中 > 待处理 > 已完成），右上角状态筛选下拉，任务行右侧可修改状态（下拉）。  
- 新建待办（教师）：弹窗字段=内容、时间（datetime-local）、标签（审核/学习/资产/会议/其他）。  
- 快速分发事务（教师）：弹窗选择“项目组”+ 内容 + 截止时间 + 标签，批量为组内所有学生创建任务。  
- 我收到的事务（学生）：显示教师分发的任务，学生可改状态。

### 2) 学生管理（教师）
- 项目组管理：列表 + 右上角三按钮（删除/编辑/新建）。支持创建、重命名、删除组；可添加/移除成员；显示组内人数。  
- 学生列表：姓名/导师/年级/项目组，移动端压缩为多行；项目组多值用顿号分隔，过长截断，完整内容 hover/title 展示。  
- 学生详情：导师/年级/项目组（完整字符串）+ 只读周历；右上角“分发事务”弹窗（占位逻辑）。  
- 学生增删：弹窗表单；删除需二次确认。

### 3) 资产管理（教师）
- 资产列表：名称/价格/购入时间，点击选中。  
- 资产详情：显示型号、购入者、价格、购入时间；右上角“编辑”切换表单；支持上传发票/资产图片。  
- 资产增删：弹窗表单，必填=名称/价格/购入时间。

### 4) 学生端页面
- 我的空闲时间：周历可编辑。  
- 资产（只读）：同教师资产详情结构，但无增删改，图片只读展示，缺省文案“未设置/暂无图片”。

## 数据与状态
- `useTasks`：用全局数组 + 监听器模拟跨组件同步；`getSortedTasks` 负责状态排序，`addTask`/`updateTaskStatus` 为核心写操作，`formatDateTime` 生成“今日/明日/具体日期”展示。  
  ```49:58:src/origin/hooks/useTasks.ts
  const getSortedTasks = (owner?: 'teacher' | 'student') => {
    let filteredTasks = tasks;
    if (owner) filteredTasks = tasks.filter(t => t.owner === owner);
    const inProgress = filteredTasks.filter(t => t.status === 'in-progress');
    const pending = filteredTasks.filter(t => t.status === 'pending');
    const done = filteredTasks.filter(t => t.status === 'done');
    return [...inProgress, ...pending, ...done];
  }
  ```
- `useGroups`：维护项目组、成员增删、可用成员列表、组名更新等；供 Dashboard 分发和学生列表显示调用。
- `useStudents` / `useAssets`：封装增删改查及选中项 ID 更新逻辑。
- Mock 数据：`data/mock.ts` 提供 students/assets/freeSlots/tasks，初始状态由各 hook 引入。

## 复刻到手机端的关键保持点
- 布局：顶部栏 + 白色圆角内容容器 + 底部导航；移动端优先，留足底部安全区。  
- 状态排序/过滤：任务列表必须保持“进行中 > 待处理 > 已完成”的顺序；学生收到任务与教师分发同步。  
- 模态窗交互：所有增删改均走弹窗，按钮文案/校验与网页一致（必填字段禁用提交）。  
- 显示占位：无数据时展示空态文案（暂无待办/暂无学生/暂无资产/未设置/暂无图片）。  
- 文案与标签：任务标签固定五类；项目组显示使用顿号分隔与截断；按钮、标题文案保持一致。  
- 只读与编辑：学生端禁止编辑资产；教师资产详情支持编辑切换；学生详情周历只读、学生自己的周历可编辑。  
- 图片上传：教师端可更新发票/资产图，学生端仅查看；无图显示占位文字。

## 开发者快速对照
- 页面对照：`Dashboard.tsx`、`Students.tsx`、`Assets.tsx`、`StudentView.tsx`、`StudentAssets.tsx`。  
- 组件对照：`Card.tsx`、`Modal.tsx`、`WeeklyCalendar.tsx`、`BottomNav.tsx`、`ImageUpload.tsx`/`ImageDisplay.tsx`。  
- 数据/逻辑对照：`hooks` 下的任务/学生/组/资产管理；`data/mock.ts` 的初始数据结构。

保持以上结构、交互和文案，可确保手机端实现与 Web 原型 100% 对齐。 

