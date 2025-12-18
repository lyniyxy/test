import React, { useState } from 'react';
import Card from '../components/Card';
import Modal from '../components/Modal';
import { Task } from '../data/mock';
import { useTasks, TaskTag } from '../hooks/useTasks';
import { useGroups } from '../hooks/useGroups';
import { useStudents } from '../hooks/useStudents';

interface DashboardProps {
  role: 'teacher' | 'student';
  selectedStudentId?: string;
}

const statusStyle: Record<Task['status'], string> = {
  pending: 'bg-amber-50 text-amber-700 ring-amber-200',
  'in-progress': 'bg-blue-50 text-blue-700 ring-blue-200',
  done: 'bg-emerald-50 text-emerald-700 ring-emerald-200'
};

const statusOptions: { value: Task['status']; label: string }[] = [
  { value: 'pending', label: '待处理' },
  { value: 'in-progress', label: '进行中' },
  { value: 'done', label: '已完成' }
];

const tagOptions: TaskTag[] = ['审核', '学习', '资产', '会议', '其他'];

const Dashboard: React.FC<DashboardProps> = ({ role, selectedStudentId }) => {
  const { getSortedTasks, getStudentTasks, addTask, updateTaskStatus, formatDateTime } = useTasks();
  const { students } = useStudents();
  const { groups, getGroupStudents } = useGroups(students);
  const [showNewTaskModal, setShowNewTaskModal] = useState(false);
  const [showDistributeModal, setShowDistributeModal] = useState(false);
  const [dateFilter, setDateFilter] = useState<string>('');
  const [newTaskForm, setNewTaskForm] = useState({
    title: '',
    due: '',
    tag: '' as TaskTag | ''
  });
  const [distributeForm, setDistributeForm] = useState({
    groupId: '',
    title: '',
    due: '',
    tag: '' as TaskTag | ''
  });

  const sortedTasks = role === 'teacher' ? getSortedTasks('teacher') : getSortedTasks('student');
  const studentTasks = role === 'student' ? getStudentTasks() : [];

  // 根据日期过滤任务
  const filterTasksByDate = (tasks: any[]) => {
    if (!dateFilter) return tasks;

    const filterDate = new Date(dateFilter);
    const filterDateStr = filterDate.toISOString().split('T')[0]; // 格式化为YYYY-MM-DD

    return tasks.filter(task => {
      // 解析任务的到期时间
      const taskDateStr = task.due;
      let taskDate: Date | null = null;

      if (taskDateStr.includes('今日')) {
        taskDate = new Date();
        taskDate.setHours(0, 0, 0, 0);
      } else if (taskDateStr.includes('明日')) {
        taskDate = new Date();
        taskDate.setDate(taskDate.getDate() + 1);
        taskDate.setHours(0, 0, 0, 0);
      } else if (taskDateStr.includes('月') && taskDateStr.includes('日')) {
        // 处理类似 "12月28日 14:30" 的格式
        const monthMatch = taskDateStr.match(/(\d+)月(\d+)日/);
        if (monthMatch) {
          const [, month, day] = monthMatch;
          const currentYear = new Date().getFullYear();
          taskDate = new Date(currentYear, parseInt(month) - 1, parseInt(day));
        }
      }

      if (taskDate) {
        const taskDateStr = taskDate.toISOString().split('T')[0];
        return taskDateStr === filterDateStr;
      }

      return false;
    });
  };

  const filteredTasks = filterTasksByDate(role === 'student' ? studentTasks : sortedTasks);

  const handleNewTask = () => {
    if (newTaskForm.title && newTaskForm.due && newTaskForm.tag) {
      const formattedDue = formatDateTime(newTaskForm.due);
      addTask({
        title: newTaskForm.title,
        due: formattedDue,
        tag: newTaskForm.tag,
        owner: 'teacher',
        status: 'pending'
      });
      setNewTaskForm({ title: '', due: '', tag: '' });
      setShowNewTaskModal(false);
    }
  };

  const handleDistributeTask = () => {
    if (distributeForm.groupId && distributeForm.title && distributeForm.due && distributeForm.tag) {
      const formattedDue = formatDateTime(distributeForm.due);
      const groupStudents = getGroupStudents(distributeForm.groupId);
      
      // 为组内每个学生创建任务
      groupStudents.forEach(student => {
        addTask({
          title: distributeForm.title,
          due: formattedDue,
          tag: distributeForm.tag,
          owner: 'student',
          status: 'pending'
        });
      });

      setDistributeForm({ groupId: '', title: '', due: '', tag: '' });
      setShowDistributeModal(false);
    }
  };

  return (
    <div className="space-y-4">
        <Card
          title="今日待办事项"
          description="优先处理到期任务"
          action={
            <div className="flex items-center gap-2">
              <input
                type="date"
                value={dateFilter}
                onChange={(e) => setDateFilter(e.target.value)}
                className="rounded-lg border border-slate-200 bg-white px-2 py-1 text-xs focus:border-blue-400 focus:outline-none"
                placeholder="选择日期筛选"
              />
              <button
                className="rounded-lg bg-slate-100 px-2 py-1 text-xs text-slate-600 hover:bg-slate-200"
                onClick={() => setDateFilter('')}
              >
                清除
              </button>
              {role === 'teacher' && (
                <button
                  className="rounded-lg bg-blue-600 px-3 py-1.5 text-xs text-white shadow-sm hover:bg-blue-700"
                  onClick={() => setShowNewTaskModal(true)}
                >
                  新建
                </button>
              )}
              {role === 'teacher' && (
                <button
                  className="rounded-lg bg-green-600 px-3 py-1.5 text-xs text-white shadow-sm hover:bg-green-700"
                  onClick={() => setShowDistributeModal(true)}
                >
                  分发
                </button>
              )}
            </div>
          }
        >
          <div className="space-y-2">
            {filteredTasks.length === 0 ? (
              <p className="text-center text-xs text-slate-500 py-4">
                {dateFilter ? '该日期暂无待办事项' : '暂无待办事项'}
              </p>
            ) : (
              filteredTasks.map(task => (
                <div
                  key={task.id}
                  className="flex items-center justify-between rounded-xl border border-slate-100 px-3 py-2"
                >
                  <div className="flex-1">
                    <p className="text-sm font-semibold text-slate-900">{task.title}</p>
                    <p className="text-xs text-slate-500">{task.due}</p>
                  </div>
                  <div className="flex items-center gap-2">
                    {task.tag && (
                      <span className="rounded-full bg-slate-100 px-2 py-0.5 text-xs text-slate-600">
                        {task.tag}
                      </span>
                    )}
                    <select
                      value={task.status}
                      onChange={(e) => updateTaskStatus(task.id, e.target.value as Task['status'])}
                      className={`rounded-full px-2 py-1 text-xs font-medium ring-1 focus:outline-none ${statusStyle[task.status]}`}
                    >
                      {statusOptions.map(opt => (
                        <option key={opt.value} value={opt.value}>
                          {opt.label}
                        </option>
                      ))}
                    </select>
                  </div>
                </div>
              ))
            )}
          </div>
        </Card>

        {role === 'teacher' && (
          <Card
            title="快速分发事务"
            description="向项目组批量分发任务"
            action={
              <button
                className="rounded-lg bg-blue-600 px-3 py-1.5 text-xs text-white shadow-sm hover:bg-blue-700"
                onClick={() => setShowDistributeModal(true)}
              >
                分发
              </button>
            }
          >
            <p className="text-xs text-slate-500">点击分发按钮选择项目组并创建事务</p>
          </Card>
        )}

        {role === 'student' && (
          <Card
            title="我收到的事务"
            description="教师分发的任务"
            action={<span className="text-xs text-blue-600">同步</span>}
          >
            <div className="space-y-2">
              {studentTasks.length === 0 ? (
                <p className="text-center text-xs text-slate-500 py-4">暂无收到的事务</p>
              ) : (
                studentTasks.map(task => (
                  <div
                    key={task.id}
                    className="flex items-center justify-between rounded-xl border border-slate-100 px-3 py-2"
                  >
                    <div className="flex-1">
                      <p className="text-sm font-semibold text-slate-900">{task.title}</p>
                      <p className="text-xs text-slate-500">截止：{task.due}</p>
                    </div>
                    <div className="flex items-center gap-2">
                      {task.tag && (
                        <span className="rounded-full bg-slate-100 px-2 py-0.5 text-xs text-slate-600">
                          {task.tag}
                        </span>
                      )}
                      <select
                        value={task.status}
                        onChange={(e) => updateTaskStatus(task.id, e.target.value as Task['status'])}
                        className={`rounded-full px-2 py-1 text-xs font-medium ring-1 focus:outline-none ${statusStyle[task.status]}`}
                      >
                        {statusOptions.map(opt => (
                          <option key={opt.value} value={opt.value}>
                            {opt.label}
                          </option>
                        ))}
                      </select>
                    </div>
                  </div>
                ))
              )}
            </div>
          </Card>
        )}

      {role === 'teacher' && (
        <Modal open={showNewTaskModal} title="新建待办事项" onClose={() => setShowNewTaskModal(false)}>
        <div className="space-y-3">
          <label className="block">
            <span className="text-xs font-medium text-slate-600">事务内容 *</span>
            <input
              type="text"
              value={newTaskForm.title}
              onChange={(e) => setNewTaskForm({ ...newTaskForm, title: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：审核学生周报"
            />
          </label>
          <label className="block">
            <span className="text-xs font-medium text-slate-600">进行时间 *</span>
            <input
              type="datetime-local"
              value={newTaskForm.due}
              onChange={(e) => setNewTaskForm({ ...newTaskForm, due: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
            />
          </label>
          <label className="block">
            <span className="text-xs font-medium text-slate-600">标签 *</span>
            <select
              value={newTaskForm.tag}
              onChange={(e) => setNewTaskForm({ ...newTaskForm, tag: e.target.value as TaskTag })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
            >
              <option value="">请选择标签</option>
              {tagOptions.map(tag => (
                <option key={tag} value={tag}>
                  {tag}
                </option>
              ))}
            </select>
          </label>
        </div>
        <div className="flex justify-end gap-2 pt-4">
          <button
            className="rounded-xl border border-slate-200 px-4 py-2 text-sm"
            onClick={() => {
              setShowNewTaskModal(false);
              setNewTaskForm({ title: '', due: '', tag: '' });
            }}
          >
            取消
          </button>
          <button
            className="rounded-xl bg-blue-600 px-4 py-2 text-sm text-white hover:bg-blue-700 disabled:opacity-50"
            onClick={handleNewTask}
            disabled={!newTaskForm.title || !newTaskForm.due || !newTaskForm.tag}
          >
            保存
          </button>
        </div>
        </Modal>
      )}

      {role === 'teacher' && (
        <Modal open={showDistributeModal} title="快速分发事务" onClose={() => setShowDistributeModal(false)}>
          <div className="space-y-3">
            <label className="block">
              <span className="text-xs font-medium text-slate-600">选择项目组 *</span>
              <select
                value={distributeForm.groupId}
                onChange={(e) => setDistributeForm({ ...distributeForm, groupId: e.target.value })}
                className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              >
                <option value="">请选择项目组</option>
                {groups.map(group => (
                  <option key={group.id} value={group.id}>
                    {group.name} ({getGroupStudents(group.id).length}人)
                  </option>
                ))}
              </select>
            </label>
            <label className="block">
              <span className="text-xs font-medium text-slate-600">事务内容 *</span>
              <input
                type="text"
                value={distributeForm.title}
                onChange={(e) => setDistributeForm({ ...distributeForm, title: e.target.value })}
                className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
                placeholder="例如：完成实验记录"
              />
            </label>
            <label className="block">
              <span className="text-xs font-medium text-slate-600">截止时间 *</span>
              <input
                type="datetime-local"
                value={distributeForm.due}
                onChange={(e) => setDistributeForm({ ...distributeForm, due: e.target.value })}
                className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              />
            </label>
            <label className="block">
              <span className="text-xs font-medium text-slate-600">标签 *</span>
              <select
                value={distributeForm.tag}
                onChange={(e) => setDistributeForm({ ...distributeForm, tag: e.target.value as TaskTag })}
                className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              >
                <option value="">请选择标签</option>
                {tagOptions.map(tag => (
                  <option key={tag} value={tag}>
                    {tag}
                  </option>
                ))}
              </select>
            </label>
            {distributeForm.groupId && (
              <div className="rounded-lg bg-blue-50 p-2 text-xs text-blue-700">
                将向 <strong>{groups.find(g => g.id === distributeForm.groupId)?.name}</strong> 组内的{' '}
                <strong>{getGroupStudents(distributeForm.groupId).length}</strong> 名学生分发此事务
              </div>
            )}
          </div>
          <div className="flex justify-end gap-2 pt-4">
            <button
              className="rounded-xl border border-slate-200 px-4 py-2 text-sm"
              onClick={() => {
                setShowDistributeModal(false);
                setDistributeForm({ groupId: '', title: '', due: '', tag: '' });
              }}
            >
              取消
            </button>
            <button
              className="rounded-xl bg-blue-600 px-4 py-2 text-sm text-white hover:bg-blue-700 disabled:opacity-50"
              onClick={handleDistributeTask}
              disabled={!distributeForm.groupId || !distributeForm.title || !distributeForm.due || !distributeForm.tag}
            >
              确认分发
            </button>
          </div>
        </Modal>
      )}
      </div>
  );
};

export default Dashboard;



