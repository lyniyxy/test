import React, { useState } from 'react';
import Layout from './layout/Layout';
import Dashboard from './pages/Dashboard';
import Students from './pages/Students';
import Assets from './pages/Assets';
import StudentView from './pages/StudentView';
import StudentAssets from './pages/StudentAssets';

type Role = 'teacher' | 'student';
type PageKey = 'dashboard' | 'students' | 'assets' | 'studentView' | 'studentAssets';

interface NavItem {
  key: PageKey;
  label: string;
  icon: string;
  roles: Role[];
}

const navConfig: NavItem[] = [
  { key: 'dashboard', label: '首页', icon: '🏠', roles: ['teacher', 'student'] },
  { key: 'students', label: '学生管理', icon: '👥', roles: ['teacher'] },
  { key: 'assets', label: '资产管理', icon: '📦', roles: ['teacher'] },
  { key: 'studentView', label: '个人中心', icon: '👤', roles: ['student'] },
  { key: 'studentAssets', label: '实验室资产', icon: '🔬', roles: ['student'] },
];

const App: React.FC = () => {
  const [role, setRole] = useState<Role>('teacher');
  const [currentPage, setCurrentPage] = useState<PageKey>('dashboard');
  const [selectedStudentId, setSelectedStudentId] = useState<string>('');

  const availableNavItems = navConfig.filter(item => item.roles.includes(role));

  const handleNavigate = (key: PageKey) => {
    setCurrentPage(key);
  };

  const handleRoleChange = (newRole: Role, studentId?: string) => {
    setRole(newRole);
    if (newRole === 'student') {
      if (studentId) {
        setSelectedStudentId(studentId);
      } else if (!selectedStudentId) {
        // 默认选择第一个学生
        setSelectedStudentId('s1');
      }
    } else {
      // 教师端不需要选择学生
      setSelectedStudentId('');
    }
    // 重置到首页
    setCurrentPage('dashboard');
  };

  const renderPage = () => {
    const commonProps = { role, selectedStudentId };

    switch (currentPage) {
      case 'dashboard':
        return <Dashboard {...commonProps} />;
      case 'students':
        return <Students />;
      case 'assets':
        return <Assets />;
      case 'studentView':
        return <StudentView selectedStudentId={selectedStudentId} />;
      case 'studentAssets':
        return <StudentAssets selectedStudentId={selectedStudentId} />;
      default:
        return <Dashboard {...commonProps} />;
    }
  };

  return (
    <Layout
      role={role}
      navItems={availableNavItems}
      activeKey={currentPage}
      selectedStudentId={selectedStudentId}
      onNavigate={handleNavigate}
      onRoleChange={handleRoleChange}
    >
      {renderPage()}
    </Layout>
  );
};

export default App;