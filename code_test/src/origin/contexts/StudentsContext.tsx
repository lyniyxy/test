import React, { createContext, useContext, useState, ReactNode } from 'react';
import { students as initialStudents, Student, freeSlots as initialFreeSlots } from '../data/mock';

export interface DaySlot {
  day: string;
  slots: string[];
}

export interface StudentFreeSlots {
  studentId: string;
  slots: DaySlot[];
}

interface StudentsContextType {
  students: Student[];
  addStudent: (student: Omit<Student, 'id'>) => Student;
  deleteStudent: (id: string) => void;
  updateStudent: (id: string, updates: Partial<Student>) => void;
  getStudentFreeSlots: (studentId: string) => DaySlot[];
  updateStudentFreeSlots: (studentId: string, slots: DaySlot[]) => void;
}

const StudentsContext = createContext<StudentsContextType | undefined>(undefined);

export const StudentsProvider: React.FC<{ children: ReactNode }> = ({ children }) => {
  const [students, setStudents] = useState<Student[]>(initialStudents);
  const [studentsFreeSlots, setStudentsFreeSlots] = useState<StudentFreeSlots[]>(
    initialStudents.map(student => ({
      studentId: student.id,
      slots: initialFreeSlots as DaySlot[]
    }))
  );

  const addStudent = (student: Omit<Student, 'id'>) => {
    const newStudent: Student = {
      ...student,
      id: `s${Date.now()}`
    };
    setStudents(prev => [...prev, newStudent]);
    
    // 为新学生初始化空闲时间
    setStudentsFreeSlots(prev => [...prev, {
      studentId: newStudent.id,
      slots: initialFreeSlots as DaySlot[]
    }]);
    
    return newStudent;
  };

  const deleteStudent = (id: string) => {
    setStudents(prev => prev.filter(s => s.id !== id));
    setStudentsFreeSlots(prev => prev.filter(s => s.studentId !== id));
  };

  const updateStudent = (id: string, updates: Partial<Student>) => {
    setStudents(prev => prev.map(s => (s.id === id ? { ...s, ...updates } : s)));
  };

  const getStudentFreeSlots = (studentId: string): DaySlot[] => {
    const studentSlots = studentsFreeSlots.find(s => s.studentId === studentId);
    return studentSlots?.slots || (initialFreeSlots as DaySlot[]);
  };

  const updateStudentFreeSlots = (studentId: string, slots: DaySlot[]) => {
    setStudentsFreeSlots(prev => {
      const exists = prev.find(s => s.studentId === studentId);
      if (exists) {
        return prev.map(s => s.studentId === studentId ? { ...s, slots } : s);
      } else {
        return [...prev, { studentId, slots }];
      }
    });
  };

  return (
    <StudentsContext.Provider value={{
      students,
      addStudent,
      deleteStudent,
      updateStudent,
      getStudentFreeSlots,
      updateStudentFreeSlots
    }}>
      {children}
    </StudentsContext.Provider>
  );
};

export const useStudents = () => {
  const context = useContext(StudentsContext);
  if (!context) {
    throw new Error('useStudents must be used within StudentsProvider');
  }
  return context;
};
