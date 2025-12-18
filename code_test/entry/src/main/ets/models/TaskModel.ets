/**
 * 任务数据模型
 */
export enum TaskStatus {
  PENDING = 'pending',
  IN_PROGRESS = 'in-progress',
  DONE = 'done'
}

export type TaskTag = '审核' | '学习' | '资产' | '会议' | '其他';

export interface TaskModel {
  id: string;
  title: string;
  owner: 'teacher' | 'student';
  due: string;
  status: TaskStatus;
  tag?: TaskTag;
}

export interface AssignedTask {
  id: string;
  title: string;
  studentId: string;
  dueTime: string;
  assignedBy: string;
  status: TaskStatus;
}

// 任务创建参数接口
export interface CreateTaskParams {
  title: string;
  due: string;
  tag: TaskTag;
  owner: 'teacher' | 'student';
}

// 分配任务参数接口
export interface AssignTaskParams {
  title: string;
  studentId: string;
  dueTime: string;
  assignedBy: string;
}
