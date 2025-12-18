import { useState, useEffect } from 'react';
import { todayTasks as initialTasks, studentTasks as initialStudentTasks, Task } from '../data/mock';

export type TaskTag = '审核' | '学习' | '资产' | '会议' | '其他';

// 共享任务状态，模拟全局数据同步
let globalTasks: Task[] = [...initialTasks, ...initialStudentTasks];
let taskListeners: Array<() => void> = [];

const notifyListeners = () => {
  taskListeners.forEach(listener => listener());
};

export const useTasks = () => {
  const [tasks, setTasks] = useState<Task[]>(globalTasks);

  // 监听全局任务变化
  useEffect(() => {
    const listener = () => {
      setTasks([...globalTasks]);
    };
    taskListeners.push(listener);
    return () => {
      taskListeners = taskListeners.filter(l => l !== listener);
    };
  }, []);

  const addTask = (task: Omit<Task, 'id'>) => {
    const newTask: Task = {
      ...task,
      id: `task${Date.now()}-${Math.random().toString(36).substr(2, 9)}`
    };
    globalTasks = [...globalTasks, newTask];
    setTasks([...globalTasks]);
    notifyListeners();
    return newTask;
  };

  const updateTaskStatus = (id: string, status: Task['status']) => {
    globalTasks = globalTasks.map(task => (task.id === id ? { ...task, status } : task));
    setTasks([...globalTasks]);
    notifyListeners();
  };

  const getTasksByStatus = (status: Task['status']) => {
    return tasks.filter(task => task.status === status);
  };

  const getSortedTasks = (owner?: 'teacher' | 'student') => {
    let filteredTasks = tasks;
    if (owner) {
      filteredTasks = tasks.filter(t => t.owner === owner);
    }
    const inProgress = filteredTasks.filter(t => t.status === 'in-progress');
    const pending = filteredTasks.filter(t => t.status === 'pending');
    const done = filteredTasks.filter(t => t.status === 'done');
    return [...inProgress, ...pending, ...done];
  };

  const getStudentTasks = () => {
    return getSortedTasks('student');
  };

  const formatDateTime = (dateTime: string): string => {
    try {
      const date = new Date(dateTime);
      const now = new Date();
      const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
      const taskDate = new Date(date.getFullYear(), date.getMonth(), date.getDate());
      
      if (taskDate.getTime() === today.getTime()) {
        return `今日 ${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`;
      } else if (taskDate.getTime() === today.getTime() + 86400000) {
        return `明日 ${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`;
      } else {
        return `${date.getMonth() + 1}月${date.getDate()}日 ${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`;
      }
    } catch {
      return dateTime;
    }
  };

  return {
    tasks,
    addTask,
    updateTaskStatus,
    getTasksByStatus,
    getSortedTasks,
    getStudentTasks,
    formatDateTime
  };
};

