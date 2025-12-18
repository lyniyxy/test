import React, { useState, useEffect } from 'react';
import Card from '../components/Card';
import WeeklyCalendar, { DaySlot } from '../components/WeeklyCalendar';
import { freeSlots } from '../data/mock';

interface StudentViewProps {
  selectedStudentId?: string;
}

const StudentView: React.FC<StudentViewProps> = ({ selectedStudentId }) => {
  const [slots, setSlots] = useState<DaySlot[]>(freeSlots as DaySlot[]);

  // 从localStorage加载学生的空闲时间
  useEffect(() => {
    if (selectedStudentId) {
      const savedSlots = localStorage.getItem(`student_free_slots_${selectedStudentId}`);
      if (savedSlots) {
        setSlots(JSON.parse(savedSlots));
      } else {
        setSlots(freeSlots as DaySlot[]);
      }
    }
  }, [selectedStudentId]);

  // 保存空闲时间到localStorage
  useEffect(() => {
    if (selectedStudentId) {
      localStorage.setItem(`student_free_slots_${selectedStudentId}`, JSON.stringify(slots));
    }
  }, [slots, selectedStudentId]);

  const toggleSlot = (day: string, slot: string) => {
    setSlots(prev =>
      prev.map(item => {
        if (item.day !== day) return item;
        const exists = item.slots.includes(slot);
        return {
          ...item,
          slots: exists ? item.slots.filter(s => s !== slot) : [...item.slots, slot]
        };
      })
    );
  };

  return (
    <div className="space-y-4">
      <Card title="设置我的空闲时间" description="点击格子以切换空闲时段">
        <WeeklyCalendar data={slots} editable onToggle={toggleSlot} />
      </Card>
    </div>
  );
};

export default StudentView;


