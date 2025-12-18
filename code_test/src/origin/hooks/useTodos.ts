import { useState } from 'react';

export interface Todo {
  id: string;
  title: string;
  completed: boolean;
  createdAt: string;
}

const initialTodos: Todo[] = [
  { id: 'todo1', title: '完成设备安装调试', completed: true, createdAt: '2024-08-16' },
  { id: 'todo2', title: '建立使用登记表', completed: false, createdAt: '2024-08-16' },
  { id: 'todo3', title: '培训学生操作规范', completed: false, createdAt: '2024-08-17' },
  { id: 'todo4', title: '安装专业软件', completed: true, createdAt: '2024-10-03' },
  { id: 'todo5', title: '配置网络环境', completed: true, createdAt: '2024-10-03' },
  { id: 'todo6', title: '性能测试报告', completed: false, createdAt: '2024-10-04' },
  { id: 'todo7', title: '校准设备精度', completed: false, createdAt: '2025-01-09' },
  { id: 'todo8', title: '编写使用手册', completed: false, createdAt: '2025-01-09' }
];

export const useTodos = () => {
  const [todos, setTodos] = useState<Todo[]>(initialTodos);

  const toggleTodo = (id: string) => {
    setTodos(todos.map(todo => (todo.id === id ? { ...todo, completed: !todo.completed } : todo)));
  };

  const addTodo = (title: string) => {
    const newTodo: Todo = {
      id: `todo${Date.now()}`,
      title: title.trim(),
      completed: false,
      createdAt: new Date().toISOString().split('T')[0]
    };
    setTodos([...todos, newTodo]);
    return newTodo;
  };

  const deleteTodo = (id: string) => {
    setTodos(todos.filter(todo => todo.id !== id));
  };

  const completedTodos = todos.filter(t => t.completed);
  const pendingTodos = todos.filter(t => !t.completed);

  return {
    todos,
    completedTodos,
    pendingTodos,
    toggleTodo,
    addTodo,
    deleteTodo
  };
};


