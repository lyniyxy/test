import React from 'react';
import { useStudents } from '../hooks/useStudents';

type Role = 'teacher' | 'student';

interface TopbarProps {
  role: Role;
  selectedStudentId?: string;
  onRoleChange: (role: Role, studentId?: string) => void;
}

const Topbar: React.FC<TopbarProps> = ({ role, selectedStudentId, onRoleChange }) => {
  const { students } = useStudents();
  return (
    <header className="sticky top-0 z-20 border-b border-slate-200 bg-white/95 backdrop-blur-lg shadow-sm">
      <div className="mx-auto max-w-md px-4 py-3">
        <div className="flex items-center justify-between">
          <div className="flex-1">
            <h1 className="text-base font-semibold text-slate-900">实验室管理系统</h1>
            <p className="text-xs text-slate-500">Lab Management System</p>
          </div>
          <div className="flex items-center gap-2">
            <div className="flex items-center rounded-full bg-slate-100 px-1.5 py-0.5 text-xs">
              <button
                className={`rounded-full px-2.5 py-1 transition ${
                  role === 'teacher' ? 'bg-blue-600 text-white shadow-sm' : 'text-slate-600'
                }`}
                onClick={() => onRoleChange('teacher')}
              >
                教师
              </button>
              <button
                className={`rounded-full px-2.5 py-1 transition ${
                  role === 'student' ? 'bg-blue-600 text-white shadow-sm' : 'text-slate-600'
                }`}
                onClick={() => onRoleChange('student')}
              >
                学生
              </button>
            </div>
            {role === 'student' && (
              <select
                value={selectedStudentId || ''}
                onChange={(e) => onRoleChange('student', e.target.value)}
                className="rounded-lg border border-slate-200 bg-white px-2 py-1 text-xs focus:border-blue-400 focus:outline-none"
              >
                {students.map(student => (
                  <option key={student.id} value={student.id}>
                    {student.name}
                  </option>
                ))}
              </select>
            )}
            <div className="h-8 w-8 rounded-full bg-gradient-to-br from-blue-500 to-blue-600 flex items-center justify-center text-xs font-semibold text-white">
              {role === 'teacher' ? '师' : selectedStudentId ? students.find(s => s.id === selectedStudentId)?.name.slice(0, 2) || '生' : '生'}
            </div>
          </div>
        </div>
      </div>
    </header>
  );
};

export default Topbar;

