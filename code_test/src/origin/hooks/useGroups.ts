import { useState } from 'react';
import { Student } from '../data/mock';

export interface ProjectGroup {
  id: string;
  name: string;
  studentIds: string[];
}

const initialGroups: ProjectGroup[] = [
  { id: 'g1', name: '计算光学', studentIds: ['s1'] },
  { id: 'g2', name: '智能感知', studentIds: ['s2', 's4'] },
  { id: 'g3', name: '机器人', studentIds: ['s3', 's5'] }
];

export const useGroups = (students: Student[]) => {
  const [groups, setGroups] = useState<ProjectGroup[]>(initialGroups);

  const addGroup = (name: string) => {
    const newGroup: ProjectGroup = {
      id: `g${Date.now()}`,
      name,
      studentIds: []
    };
    setGroups([...groups, newGroup]);
    return newGroup;
  };

  const updateGroup = (id: string, updates: Partial<ProjectGroup>) => {
    setGroups(groups.map(g => (g.id === id ? { ...g, ...updates } : g)));
  };

  const deleteGroup = (id: string) => {
    setGroups(groups.filter(g => g.id !== id));
  };

  const addStudentToGroup = (groupId: string, studentId: string) => {
    setGroups(
      groups.map(g => {
        if (g.id === groupId && !g.studentIds.includes(studentId)) {
          return { ...g, studentIds: [...g.studentIds, studentId] };
        }
        return g;
      })
    );
  };

  const removeStudentFromGroup = (groupId: string, studentId: string) => {
    setGroups(
      groups.map(g => {
        if (g.id === groupId) {
          return { ...g, studentIds: g.studentIds.filter(id => id !== studentId) };
        }
        return g;
      })
    );
  };

  const getGroupStudents = (groupId: string): Student[] => {
    const group = groups.find(g => g.id === groupId);
    if (!group) return [];
    return students.filter(s => group.studentIds.includes(s.id));
  };

  const getAvailableStudents = (groupId: string): Student[] => {
    const group = groups.find(g => g.id === groupId);
    if (!group) return students;
    return students.filter(s => !group.studentIds.includes(s.id));
  };

  return {
    groups,
    addGroup,
    updateGroup,
    deleteGroup,
    addStudentToGroup,
    removeStudentFromGroup,
    getGroupStudents,
    getAvailableStudents
  };
};

