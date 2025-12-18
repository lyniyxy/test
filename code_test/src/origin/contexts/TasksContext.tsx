import React, { createContext, useContext, useState, ReactNode } from 'react';

export interface StudentTask {
  id: string;
  title: string;
  studentId: string;
  dueTime: string;
  assignedBy: string;
  status: 'pending' | 'in-progress' | 'done';
  createdAt: string;
}

interface TasksContextType {
  tasks: StudentTask[];
  addTask: (task: Omit<StudentTask, 'id' | 'createdAt' | 'status'>) => StudentTask;
  updateTaskStatus: (taskId: string, status: StudentTask['status']) => void;
  deleteTask: (taskId: string) => void;
  getStudentTasks: (studentId: string) => StudentTask[];
}

const TasksContext = createContext<TasksContextType | undefined>(undefined);

export const TasksProvider: React.FC<{ children: ReactNode }> = ({ children }) => {
  const [tasks, setTasks] = useState<StudentTask[]>([]);

  const addTask = (task: Omit<StudentTask, 'id' | 'createdAt' | 'status'>) => {
    const newTask: StudentTask = {
      ...task,
      id: `task${Date.now()}`,
      status: 'pending',
      createdAt: new Date().toISOString()
    };
    setTasks(prev => [...prev, newTask]);
    return newTask;
  };

  const updateTaskStatus = (taskId: string, status: StudentTask['status']) => {
    setTasks(prev => prev.map(task => 
      task.id === taskId ? { ...task, status } : task
    ));
  };

  const deleteTask = (taskId: string) => {
    setTasks(prev => prev.filter(task => task.id !== taskId));
  };

  const getStudentTasks = (studentId: string): StudentTask[] => {
    return tasks.filter(task => task.studentId === studentId);
  };

  return (
    <TasksContext.Provider value={{
      tasks,
      addTask,
      updateTaskStatus,
      deleteTask,
      getStudentTasks
    }}>
      {children}
    </TasksContext.Provider>
  );
};

export const useTasks = () => {
  const context = useContext(TasksContext);
  if (!context) {
    throw new Error('useTasks must be used within TasksProvider');
  }
  return context;
};
