import React from 'react';
import Topbar from './Topbar';
import BottomNav from './BottomNav';

type Role = 'teacher' | 'student';
type NavKey = 'dashboard' | 'students' | 'assets' | 'studentView' | 'studentAssets';

interface NavItem {
  key: NavKey;
  label: string;
  icon: string;
}

interface LayoutProps {
  role: Role;
  navItems: NavItem[];
  activeKey: NavKey;
  selectedStudentId?: string;
  onNavigate: (key: NavKey) => void;
  onRoleChange: (role: Role, studentId?: string) => void;
  children: React.ReactNode;
}

const Layout: React.FC<LayoutProps> = ({
  role,
  navItems,
  activeKey,
  selectedStudentId,
  onNavigate,
  onRoleChange,
  children
}) => {
  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-blue-50 text-slate-900 pb-20">
      <Topbar role={role} selectedStudentId={selectedStudentId} onRoleChange={onRoleChange} />
      <main className="mx-auto max-w-md px-4 py-4">
        <div className="rounded-2xl bg-white/80 p-4 shadow-sm backdrop-blur">
          {children}
        </div>
      </main>
      <BottomNav items={navItems} activeKey={activeKey} onNavigate={onNavigate} />
    </div>
  );
};

export default Layout;


