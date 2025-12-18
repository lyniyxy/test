import React from 'react';

type NavKey = 'dashboard' | 'students' | 'assets' | 'studentView';

interface NavItem {
  key: NavKey;
  label: string;
}

interface SidebarProps {
  items: NavItem[];
  activeKey: NavKey;
  onNavigate: (key: NavKey) => void;
}

const Sidebar: React.FC<SidebarProps> = ({ items, activeKey, onNavigate }) => {
  return (
    <aside className="w-64 flex-shrink-0 border-r border-slate-200 bg-white/70 backdrop-blur">
      <div className="px-4 pb-4 pt-6">
        <p className="text-xs uppercase tracking-wide text-slate-500">导航</p>
        <nav className="mt-3 space-y-2">
          {items.map(item => {
            const isActive = item.key === activeKey;
            return (
              <button
                key={item.key}
                onClick={() => onNavigate(item.key)}
                className={`flex w-full items-center justify-between rounded-xl px-3 py-3 text-sm font-medium transition ${
                  isActive
                    ? 'bg-blue-50 text-blue-700 ring-1 ring-blue-200'
                    : 'text-slate-700 hover:bg-slate-100'
                }`}
              >
                <span>{item.label}</span>
                <span
                  className={`h-2 w-2 rounded-full ${
                    isActive ? 'bg-blue-500' : 'bg-slate-300'
                  }`}
                />
              </button>
            );
          })}
        </nav>
      </div>
    </aside>
  );
};

export default Sidebar;



