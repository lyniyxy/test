import React from 'react';

export interface DaySlot {
  day: string;
  slots: string[];
}

interface WeeklyCalendarProps {
  data: DaySlot[];
  editable?: boolean;
  onToggle?: (day: string, slot: string) => void;
}

const SLOT_ORDER = ['上午', '下午', '晚上'];
const DAY_ORDER = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];

const WeeklyCalendar: React.FC<WeeklyCalendarProps> = ({ data, editable = false, onToggle }) => {
  const getCellState = (day: string, slot: string) => {
    const dayData = data.find(item => item.day === day);
    return dayData?.slots.includes(slot);
  };

  const handleToggle = (day: string, slot: string) => {
    if (!editable || !onToggle) return;
    onToggle(day, slot);
  };

  return (
    <div className="overflow-hidden rounded-xl border border-slate-200">
      <div className="grid grid-cols-8 bg-slate-50 text-xs font-semibold text-slate-600">
        <div className="px-3 py-2 text-left">时间</div>
        {DAY_ORDER.map(day => (
          <div key={day} className="px-3 py-2 text-center">
            {day}
          </div>
        ))}
      </div>
      {SLOT_ORDER.map(slot => (
        <div key={slot} className="grid grid-cols-8 border-t border-slate-100 text-sm">
          <div className="bg-slate-50 px-3 py-2 font-medium text-slate-700">{slot}</div>
          {DAY_ORDER.map(day => {
            const active = getCellState(day, slot);
            return (
              <button
                key={day}
                onClick={() => handleToggle(day, slot)}
                className={`h-full px-3 py-2 transition ${
                  active
                    ? 'bg-blue-50 text-blue-700 ring-1 ring-blue-200'
                    : 'text-slate-600 hover:bg-slate-50'
                }`}
              >
                {active ? '空闲' : editable ? '点击设置' : '—'}
              </button>
            );
          })}
        </div>
      ))}
    </div>
  );
};

export default WeeklyCalendar;



