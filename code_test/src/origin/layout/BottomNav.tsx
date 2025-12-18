import React from 'react';

type NavKey = 'dashboard' | 'students' | 'assets' | 'studentView' | 'studentAssets';

interface NavItem {
  key: NavKey;
  label: string;
  icon: string;
}

interface BottomNavProps {
  items: NavItem[];
  activeKey: NavKey;
  onNavigate: (key: NavKey) => void;
}

const BottomNav: React.FC<BottomNavProps> = ({ items, activeKey, onNavigate }) => {
  return (
    <nav className="fixed bottom-0 left-0 right-0 z-50 border-t border-slate-200 bg-white/95 backdrop-blur-lg shadow-lg">
      <div className="mx-auto flex max-w-md items-center justify-around px-4 py-2">
        {items.map(item => {
          const isActive = item.key === activeKey;
          return (
            <button
              key={item.key}
              onClick={() => onNavigate(item.key)}
              className={`flex flex-col items-center justify-center gap-1 rounded-xl px-4 py-2 transition ${
                isActive ? 'text-blue-600' : 'text-slate-500'
              }`}
            >
              <span className="text-xl">{item.icon}</span>
              <span className={`text-xs font-medium ${isActive ? 'text-blue-600' : 'text-slate-500'}`}>
                {item.label}
              </span>
              {isActive && <div className="h-1 w-8 rounded-full bg-blue-600" />}
            </button>
          );
        })}
      </div>
    </nav>
  );
};

export default BottomNav;

