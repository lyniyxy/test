import { useState, useEffect } from 'react';
import { students as initialStudents, Student } from '../data/mock';

// 全局学生状态，模拟全局数据同步
let globalStudents: Student[] = [...initialStudents];
let studentListeners: Array<() => void> = [];

const notifyStudentListeners = () => {
  studentListeners.forEach(listener => listener());
};

export const useStudents = () => {
  const [students, setStudents] = useState<Student[]>(globalStudents);

  // 监听全局学生变化
  useEffect(() => {
    const listener = () => {
      setStudents([...globalStudents]);
    };
    studentListeners.push(listener);
    return () => {
      studentListeners = studentListeners.filter(l => l !== listener);
    };
  }, []);

  const addStudent = (student: Omit<Student, 'id'>) => {
    const newStudent: Student = {
      ...student,
      id: `s${Date.now()}`
    };
    globalStudents = [...globalStudents, newStudent];
    setStudents([...globalStudents]);
    notifyStudentListeners();
    return newStudent;
  };

  const deleteStudent = (id: string) => {
    globalStudents = globalStudents.filter(s => s.id !== id);
    setStudents([...globalStudents]);
    notifyStudentListeners();
  };

  const updateStudent = (id: string, updates: Partial<Student>) => {
    globalStudents = globalStudents.map(s => (s.id === id ? { ...s, ...updates } : s));
    setStudents([...globalStudents]);
    notifyStudentListeners();
  };

  return {
    students,
    addStudent,
    deleteStudent,
    updateStudent
  };
};


