import React, { useMemo, useState, useEffect } from 'react';
import Card from '../components/Card';
import Modal from '../components/Modal';
import WeeklyCalendar, { DaySlot } from '../components/WeeklyCalendar';
import { freeSlots, Student } from '../data/mock';
import { useStudents } from '../hooks/useStudents';
import { useGroups } from '../hooks/useGroups';

const Students: React.FC = () => {
  const { students, addStudent, deleteStudent } = useStudents();
  const {
    groups,
    addGroup,
    updateGroup,
    deleteGroup,
    addStudentToGroup,
    removeStudentFromGroup,
    getGroupStudents,
    getAvailableStudents
  } = useGroups(students);
  const [selectedId, setSelectedId] = useState<string>(students[0]?.id ?? '');
  const [selectedGroupId, setSelectedGroupId] = useState<string>(groups[0]?.id ?? '');
  const [modal, setModal] = useState<'add' | 'delete' | 'assign' | 'group' | 'editGroup' | 'deleteGroup' | null>(null);
  const [formData, setFormData] = useState({
    name: '',
    mentor: '',
    grade: '',
    group: ''
  });
  const [groupFormData, setGroupFormData] = useState({
    name: ''
  });
  const [deleteTargetId, setDeleteTargetId] = useState<string>('');
  const [deleteGroupId, setDeleteGroupId] = useState<string>('');
  const [studentFreeSlots, setStudentFreeSlots] = useState<DaySlot[]>(freeSlots as DaySlot[]);

  const selectedStudent = useMemo(() => students.find(s => s.id === selectedId), [students, selectedId]);
  const selectedGroup = useMemo(() => groups.find(g => g.id === selectedGroupId), [groups, selectedGroupId]);

  // 加载选中学生的空闲时间
  useEffect(() => {
    if (selectedId) {
      const savedSlots = localStorage.getItem(`student_free_slots_${selectedId}`);
      if (savedSlots) {
        setStudentFreeSlots(JSON.parse(savedSlots));
      } else {
        setStudentFreeSlots(freeSlots as DaySlot[]);
      }
    }
  }, [selectedId]);

  // 获取学生所属的项目组名称列表
  const getStudentGroups = (studentId: string): string[] => {
    return groups
      .filter(g => g.studentIds.includes(studentId))
      .map(g => g.name);
  };

  // 格式化项目组显示（多个用顿号隔开，过长用...）
  const formatGroupsDisplay = (groups: string[], maxLength: number = 20): string => {
    const groupsStr = groups.join('、');
    if (groupsStr.length <= maxLength) {
      return groupsStr || '未分组';
    }
    return groupsStr.substring(0, maxLength - 2) + '...';
  };

  const handleOpen = (type: 'add' | 'delete' | 'assign' | 'group' | 'editGroup' | 'deleteGroup') => {
    setModal(type);
    if (type === 'add') {
      setFormData({ name: '', mentor: '', grade: '', group: '' });
    } else if (type === 'delete') {
      setDeleteTargetId(selectedId);
    } else if (type === 'group') {
      setGroupFormData({ name: '' });
    } else if (type === 'editGroup' && selectedGroup) {
      setGroupFormData({ name: selectedGroup.name });
    } else if (type === 'deleteGroup') {
      setDeleteGroupId(selectedGroupId);
    }
  };
  const handleClose = () => {
    setModal(null);
    setFormData({ name: '', mentor: '', grade: '', group: '' });
    setGroupFormData({ name: '' });
    setDeleteTargetId('');
    setDeleteGroupId('');
  };

  const handleAddStudent = () => {
    if (formData.name && formData.mentor && formData.grade && formData.group) {
      const newStudent = addStudent(formData);
      setSelectedId(newStudent.id);
      handleClose();
    }
  };

  const handleDeleteStudent = () => {
    if (deleteTargetId) {
      deleteStudent(deleteTargetId);
      if (selectedId === deleteTargetId) {
        setSelectedId(students.find(s => s.id !== deleteTargetId)?.id ?? students[0]?.id ?? '');
      }
      handleClose();
    }
  };

  const handleAddGroup = () => {
    if (groupFormData.name) {
      addGroup(groupFormData.name);
      handleClose();
    }
  };

  const handleUpdateGroup = () => {
    if (selectedGroupId && groupFormData.name) {
      updateGroup(selectedGroupId, { name: groupFormData.name });
      handleClose();
    }
  };

  const handleDeleteGroup = () => {
    if (deleteGroupId) {
      deleteGroup(deleteGroupId);
      if (selectedGroupId === deleteGroupId) {
        setSelectedGroupId(groups.find(g => g.id !== deleteGroupId)?.id ?? groups[0]?.id ?? '');
      }
      handleClose();
    }
  };

  return (
    <div className="space-y-4">
      <div className="space-y-4">
        <Card
          title="项目组管理"
          description="管理项目组及成员"
          action={
            <div className="flex flex-wrap gap-2">
              <button
                className="rounded-xl border border-slate-200 px-2 py-1.5 text-xs font-medium text-slate-700 hover:border-blue-200 hover:text-blue-700 whitespace-nowrap"
                onClick={() => handleOpen('deleteGroup')}
                disabled={!selectedGroupId}
              >
                删除
              </button>
              <button
                className="rounded-xl border border-blue-200 bg-blue-50 px-2 py-1.5 text-xs font-medium text-blue-700 hover:bg-blue-100 whitespace-nowrap"
                onClick={() => handleOpen('editGroup')}
                disabled={!selectedGroupId}
              >
                编辑
              </button>
              <button
                className="rounded-xl bg-blue-600 px-2 py-1.5 text-xs font-medium text-white shadow hover:bg-blue-700 whitespace-nowrap"
                onClick={() => handleOpen('group')}
              >
                新建
              </button>
            </div>
          }
        >
          <div className="overflow-hidden rounded-xl border border-slate-200">
            <div className="max-h-48 overflow-y-auto divide-y divide-slate-100">
              {groups.length === 0 ? (
                <div className="px-3 py-8 text-center text-sm text-slate-500">暂无项目组</div>
              ) : (
                groups.map(group => (
                  <button
                    key={group.id}
                    onClick={() => setSelectedGroupId(group.id)}
                    className={`w-full px-3 py-3 text-left transition ${
                      group.id === selectedGroupId
                        ? 'bg-blue-50 text-blue-800'
                        : 'hover:bg-slate-50 text-slate-800'
                    }`}
                  >
                    <div className="flex items-center justify-between">
                      <span className="font-semibold">{group.name}</span>
                      <span className="text-xs text-slate-500">
                        {getGroupStudents(group.id).length} 人
                      </span>
                    </div>
                  </button>
                ))
              )}
            </div>
          </div>
          {selectedGroup && (
            <div className="mt-4 space-y-2">
              <div className="flex items-center justify-between text-sm font-semibold text-slate-800">
                <span>组内成员</span>
                <span className="text-xs text-slate-500">
                  {getGroupStudents(selectedGroupId).length} / {students.length}
                </span>
              </div>
              <div className="max-h-32 overflow-y-auto space-y-1">
                {getGroupStudents(selectedGroupId).length === 0 ? (
                  <p className="text-xs text-slate-500 py-2 text-center">暂无成员</p>
                ) : (
                  getGroupStudents(selectedGroupId).map(student => (
                    <div
                      key={student.id}
                      className="flex items-center justify-between rounded-lg border border-slate-200 bg-white px-2 py-1.5"
                    >
                      <span className="text-xs text-slate-900">{student.name}</span>
                      <button
                        onClick={(e) => {
                          e.stopPropagation();
                          removeStudentFromGroup(selectedGroupId, student.id);
                        }}
                        className="rounded px-1.5 py-0.5 text-xs text-red-600 hover:bg-red-50"
                      >
                        移除
                      </button>
                    </div>
                  ))
                )}
              </div>
              {getAvailableStudents(selectedGroupId).length > 0 && (
                <div className="mt-2">
                  <select
                    onChange={(e) => {
                      if (e.target.value) {
                        addStudentToGroup(selectedGroupId, e.target.value);
                        e.target.value = '';
                      }
                    }}
                    className="w-full rounded-lg border border-slate-200 px-2 py-1.5 text-xs focus:border-blue-400 focus:outline-none"
                    defaultValue=""
                  >
                    <option value="">添加成员...</option>
                    {getAvailableStudents(selectedGroupId).map(student => (
                      <option key={student.id} value={student.id}>
                        {student.name}
                      </option>
                    ))}
                  </select>
                </div>
              )}
            </div>
          )}
        </Card>

        <Card
          title="学生列表"
          description="可筛选、管理学生信息"
          action={
            <div className="flex gap-2">
              <button
                className="rounded-xl border border-slate-200 px-3 py-2 text-sm font-medium text-slate-700 hover:border-blue-200 hover:text-blue-700"
                onClick={() => handleOpen('delete')}
              >
                删除学生
              </button>
              <button
                className="rounded-xl bg-blue-600 px-3 py-2 text-sm font-medium text-white shadow hover:bg-blue-700"
                onClick={() => handleOpen('add')}
              >
                添加学生
              </button>
            </div>
          }
        >
          <div className="overflow-hidden rounded-xl border border-slate-200">
            <div className="hidden bg-slate-50 px-3 py-2 text-xs font-semibold text-slate-600 sm:grid sm:grid-cols-4">
              <div>姓名</div>
              <div>导师</div>
              <div>年级</div>
              <div>项目组</div>
            </div>
            <div className="max-h-96 overflow-y-auto divide-y divide-slate-100">
              {students.length === 0 ? (
                <div className="px-3 py-8 text-center text-sm text-slate-500">暂无学生数据</div>
              ) : (
                students.map(student => (
                  <button
                    key={student.id}
                    onClick={() => setSelectedId(student.id)}
                    className={`w-full px-3 py-3 text-left transition ${
                      student.id === selectedId
                        ? 'bg-blue-50 text-blue-800'
                        : 'hover:bg-slate-50 text-slate-800'
                    }`}
                  >
                    <div className="flex flex-col gap-1 sm:hidden">
                      <span className="font-semibold">{student.name}</span>
                      <div className="flex flex-wrap gap-2 text-xs text-slate-600">
                        <span>导师：{student.mentor}</span>
                        <span>年级：{student.grade}</span>
                        <span>组：{formatGroupsDisplay(getStudentGroups(student.id), 15)}</span>
                      </div>
                    </div>
                    <div className="hidden grid-cols-4 items-center gap-2 sm:grid">
                      <span className="font-medium">{student.name}</span>
                      <span className="text-sm">{student.mentor}</span>
                      <span className="text-sm">{student.grade}</span>
                      <span className="text-sm truncate" title={getStudentGroups(student.id).join('、')}>
                        {formatGroupsDisplay(getStudentGroups(student.id))}
                      </span>
                    </div>
                  </button>
                ))
              )}
            </div>
          </div>
        </Card>

        {selectedStudent && (
          <Card
            title="学生详情"
            description={selectedStudent.name}
            action={
              <button
                className="rounded-xl border border-blue-200 bg-blue-50 px-3 py-2 text-xs font-semibold text-blue-700 hover:bg-blue-100"
                onClick={() => handleOpen('assign')}
              >
                分发事务
              </button>
            }
          >
            <div className="space-y-2 text-sm text-slate-700">
              <p>导师：{selectedStudent.mentor}</p>
              <p>年级：{selectedStudent.grade}</p>
              <p>项目组：{getStudentGroups(selectedStudent.id).join('、') || '未分组'}</p>
            </div>
            <div className="mt-4 space-y-2">
              <div className="flex items-center justify-between text-sm font-semibold text-slate-800">
                <span>空闲时间（周历）</span>
                <span className="text-xs text-slate-500">只读</span>
              </div>
              <WeeklyCalendar data={studentFreeSlots} />
            </div>
          </Card>
        )}
      </div>

      <Modal open={modal === 'add'} title="添加学生" onClose={handleClose}>
        <div className="space-y-3">
          <label className="block">
            <span className="text-xs font-medium text-slate-600">姓名 *</span>
            <input
              type="text"
              value={formData.name}
              onChange={(e) => setFormData({ ...formData, name: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：张三"
            />
          </label>
          <label className="block">
            <span className="text-xs font-medium text-slate-600">导师 *</span>
            <input
              type="text"
              value={formData.mentor}
              onChange={(e) => setFormData({ ...formData, mentor: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：Dr. Lee"
            />
          </label>
          <label className="block">
            <span className="text-xs font-medium text-slate-600">年级 *</span>
            <input
              type="text"
              value={formData.grade}
              onChange={(e) => setFormData({ ...formData, grade: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：研一"
            />
          </label>
          <label className="block">
            <span className="text-xs font-medium text-slate-600">项目组 *</span>
            <input
              type="text"
              value={formData.group}
              onChange={(e) => setFormData({ ...formData, group: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：计算光学"
            />
          </label>
        </div>
        <div className="flex justify-end gap-2 pt-4">
          <button className="rounded-xl border border-slate-200 px-4 py-2 text-sm" onClick={handleClose}>
            取消
          </button>
          <button
            className="rounded-xl bg-blue-600 px-4 py-2 text-sm text-white hover:bg-blue-700 disabled:opacity-50"
            onClick={handleAddStudent}
            disabled={!formData.name || !formData.mentor || !formData.grade || !formData.group}
          >
            保存
          </button>
        </div>
      </Modal>

      <Modal open={modal === 'delete'} title="删除学生" onClose={handleClose}>
        <div className="space-y-3">
          <p className="text-sm text-slate-700">
            确认删除学生 <span className="font-semibold text-slate-900">{selectedStudent?.name}</span>？
          </p>
          <p className="text-xs text-slate-500">此操作无法撤销，请谨慎操作。</p>
        </div>
        <div className="flex justify-end gap-2 pt-4">
          <button className="rounded-xl border border-slate-200 px-4 py-2 text-sm" onClick={handleClose}>
            取消
          </button>
          <button className="rounded-xl bg-red-500 px-4 py-2 text-sm text-white hover:bg-red-600" onClick={handleDeleteStudent}>
            确认删除
          </button>
        </div>
      </Modal>

      <Modal open={modal === 'assign'} title="分发事务" onClose={handleClose}>
        <p className="text-sm text-slate-700">为当前学生分配任务或待办，后续可接入真实接口。</p>
        <div className="space-y-2 text-sm text-slate-600">
          <label className="block">
            <span className="text-xs text-slate-500">任务标题</span>
            <input
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：完成实验记录"
            />
          </label>
          <label className="block">
            <span className="text-xs text-slate-500">截止时间</span>
            <input
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：本周五 18:00"
            />
          </label>
        </div>
        <div className="flex justify-end gap-2 pt-3">
          <button className="rounded-xl border border-slate-200 px-3 py-2 text-sm" onClick={handleClose}>
            取消
          </button>
          <button className="rounded-xl bg-blue-600 px-3 py-2 text-sm text-white hover:bg-blue-700" onClick={handleClose}>
            确认分发
          </button>
        </div>
      </Modal>

      <Modal open={modal === 'group'} title="新建项目组" onClose={handleClose}>
        <div className="space-y-3">
          <label className="block">
            <span className="text-xs font-medium text-slate-600">项目组名称 *</span>
            <input
              type="text"
              value={groupFormData.name}
              onChange={(e) => setGroupFormData({ name: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：计算光学"
            />
          </label>
        </div>
        <div className="flex justify-end gap-2 pt-4">
          <button className="rounded-xl border border-slate-200 px-4 py-2 text-sm" onClick={handleClose}>
            取消
          </button>
          <button
            className="rounded-xl bg-blue-600 px-4 py-2 text-sm text-white hover:bg-blue-700 disabled:opacity-50"
            onClick={handleAddGroup}
            disabled={!groupFormData.name}
          >
            保存
          </button>
        </div>
      </Modal>

      <Modal open={modal === 'editGroup'} title="编辑项目组" onClose={handleClose}>
        <div className="space-y-3">
          <label className="block">
            <span className="text-xs font-medium text-slate-600">项目组名称 *</span>
            <input
              type="text"
              value={groupFormData.name}
              onChange={(e) => setGroupFormData({ name: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：计算光学"
            />
          </label>
        </div>
        <div className="flex justify-end gap-2 pt-4">
          <button className="rounded-xl border border-slate-200 px-4 py-2 text-sm" onClick={handleClose}>
            取消
          </button>
          <button
            className="rounded-xl bg-blue-600 px-4 py-2 text-sm text-white hover:bg-blue-700 disabled:opacity-50"
            onClick={handleUpdateGroup}
            disabled={!groupFormData.name}
          >
            保存
          </button>
        </div>
      </Modal>

      <Modal open={modal === 'deleteGroup'} title="删除项目组" onClose={handleClose}>
        <div className="space-y-3">
          <p className="text-sm text-slate-700">
            确认删除项目组 <span className="font-semibold text-slate-900">{selectedGroup?.name}</span>？
          </p>
          <p className="text-xs text-slate-500">此操作无法撤销，组内学生不会被删除，但会从组中移除。</p>
        </div>
        <div className="flex justify-end gap-2 pt-4">
          <button className="rounded-xl border border-slate-200 px-4 py-2 text-sm" onClick={handleClose}>
            取消
          </button>
          <button
            className="rounded-xl bg-red-500 px-4 py-2 text-sm text-white hover:bg-red-600"
            onClick={handleDeleteGroup}
          >
            确认删除
          </button>
        </div>
      </Modal>
    </div>
  );
};

export default Students;


