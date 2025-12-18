import { TaskModel, TaskStatus, AssignedTask, TaskTag, CreateTaskParams, AssignTaskParams } from '../models/TaskModel';
import { MockData } from './data/MockData';
import { DateUtils } from '../common/utils/DateUtils';

/**
 * 任务管理服务(单例模式)
 */
export class TaskService {
  private static instance: TaskService;
  private tasks: TaskModel[] = [];
  private assignedTasks: AssignedTask[] = [];
  
  private constructor() {
    this.tasks = MockData.INITIAL_TASKS.slice();
  }
  
  public static getInstance(): TaskService {
    if (!TaskService.instance) {
      TaskService.instance = new TaskService();
    }
    return TaskService.instance;
  }
  
  // 获取所有任务
  public getTasks(): TaskModel[] {
    return this.tasks.slice();
  }
  
  // 按角色和状态获取排序后的任务
  public getSortedTasks(owner?: 'teacher' | 'student'): TaskModel[] {
    let filtered = owner ? this.tasks.filter(task => task.owner === owner) : this.tasks;
    return filtered.sort((a, b) => {
      if (a.status === b.status) return 0;
      if (a.status === TaskStatus.PENDING) return -1;
      if (b.status === TaskStatus.PENDING) return 1;
      if (a.status === TaskStatus.IN_PROGRESS) return -1;
      return 1;
    });
  }
  
  // 添加任务
  public addTask(taskData: CreateTaskParams): TaskModel {
    const newTask: TaskModel = {
      id: DateUtils.generateId(),
      title: taskData.title,
      owner: taskData.owner,
      due: taskData.due,
      status: TaskStatus.PENDING,
      tag: '其他'
    };
    this.tasks.push(newTask);
    return newTask;
  }
  
  // 更新任务状态
  public updateTaskStatus(taskId: string, status: TaskStatus): void {
    const task = this.tasks.find(t => t.id === taskId);
    if (task) {
      task.status = status;
    }
    // 同步到分配任务池
    const assigned = this.assignedTasks.find(t => t.id === taskId);
    if (assigned) {
      assigned.status = status;
    }
  }
  
  // 删除任务
  public deleteTask(taskId: string): void {
    this.tasks = this.tasks.filter(t => t.id !== taskId);
  }
  
  // 为学生添加分配的任务
  public addAssignedTask(taskData: AssignTaskParams): AssignedTask {
    const newTask: AssignedTask = {
      id: DateUtils.generateId(),
      title: taskData.title,
      studentId: taskData.studentId,
      dueTime: taskData.dueTime,
      assignedBy: taskData.assignedBy,
      status: TaskStatus.PENDING
    };
    this.assignedTasks.push(newTask);
    // 同步到公共任务池（owner 为 student）
    this.tasks.push({
      id: newTask.id,
      title: newTask.title,
      owner: 'student',
      due: newTask.dueTime,
      status: TaskStatus.PENDING,
      tag: '其他'
    });
    return newTask;
  }
  
  // 获取学生的分配任务
  public getStudentTasks(studentId: string): AssignedTask[] {
    return this.assignedTasks
      .filter(task => task.studentId === studentId)
      .sort((a, b) => {
        if (a.status === b.status) return 0;
        if (a.status === TaskStatus.IN_PROGRESS) return -1;
        if (b.status === TaskStatus.IN_PROGRESS) return 1;
        if (a.status === TaskStatus.PENDING) return -1;
        if (b.status === TaskStatus.PENDING) return 1;
        return 1;
      });
  }
  
  // 更新分配任务状态
  public updateAssignedTaskStatus(taskId: string, status: TaskStatus): void {
    const task = this.assignedTasks.find(t => t.id === taskId);
    if (task) {
      task.status = status;
    }
    // 同步公共任务池
    const common = this.tasks.find(t => t.id === taskId);
    if (common) {
      common.status = status;
    }
  }
}
