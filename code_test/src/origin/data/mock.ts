export interface Task {
  id: string;
  title: string;
  owner: 'teacher' | 'student';
  due: string;
  status: 'pending' | 'in-progress' | 'done';
  tag?: string;
}

export interface Student {
  id: string;
  name: string;
  mentor: string;
  grade: string;
  group: string;
}

export interface Asset {
  id: string;
  name: string;
  price: string;
  purchasedAt: string;
  model?: string;
  purchaser?: string;
  invoiceImage?: string;
  assetImage?: string;
}

export interface NotificationItem {
  id: string;
  title: string;
  time: string;
  category: 'info' | 'warning';
}

export interface FreeSlot {
  day: string;
  slots: string[];
}

export const todayTasks: Task[] = [
  { id: 't1', title: '审核学生周报', owner: 'teacher', due: '今日 15:00', status: 'pending', tag: '审核' },
  { id: 't2', title: '实验室安全检查', owner: 'teacher', due: '今日 17:30', status: 'in-progress', tag: '安全' },
  { id: 't3', title: '提交设备采购清单', owner: 'teacher', due: '今日 20:00', status: 'pending', tag: '资产' },
  { id: 't4', title: '完成课题文献阅读', owner: 'student', due: '今日 22:00', status: 'pending', tag: '学习' }
];

export const notifications: NotificationItem[] = [
  { id: 'n1', title: '周四 14:00 与设备供应商会面', time: '10 分钟前', category: 'info' },
  { id: 'n2', title: '安全巡检计划已更新', time: '1 小时前', category: 'warning' },
  { id: 'n3', title: '设备维护记录待确认', time: '2 小时前', category: 'info' }
];

export const students: Student[] = [
  { id: 's1', name: 'Alice Chen', mentor: 'Dr. Lee', grade: '研一', group: '计算光学' },
  { id: 's2', name: 'Brian Wu', mentor: 'Dr. Lee', grade: '研二', group: '智能感知' },
  { id: 's3', name: 'Cathy Lin', mentor: 'Dr. Wang', grade: '研三', group: '机器人' },
  { id: 's4', name: 'Daniel Zhang', mentor: 'Dr. Lee', grade: '研二', group: '智能感知' },
  { id: 's5', name: 'Emily Sun', mentor: 'Dr. Wang', grade: '研一', group: '机器人' }
];

export const assets: Asset[] = [
  {
    id: 'a1',
    name: '3D 打印机',
    price: '¥18,000',
    purchasedAt: '2024-08-15',
    model: 'Creality Ender-3 V2',
    purchaser: 'Dr. Lee',
    invoiceImage: '',
    assetImage: ''
  },
  {
    id: 'a2',
    name: '高性能工作站',
    price: '¥26,000',
    purchasedAt: '2024-10-02',
    model: 'Dell Precision 7960',
    purchaser: 'Dr. Wang',
    invoiceImage: '',
    assetImage: ''
  },
  {
    id: 'a3',
    name: '激光测距仪',
    price: '¥9,500',
    purchasedAt: '2025-01-08',
    model: 'Leica DISTO D2',
    purchaser: 'Dr. Lee',
    invoiceImage: '',
    assetImage: ''
  },
  {
    id: 'a4',
    name: '示波器',
    price: '¥12,800',
    purchasedAt: '2025-02-20',
    model: 'Tektronix TBS1052B',
    purchaser: 'Dr. Wang',
    invoiceImage: '',
    assetImage: ''
  }
];

export const freeSlots: FreeSlot[] = [
  { day: '周一', slots: ['上午', '下午'] },
  { day: '周二', slots: ['下午'] },
  { day: '周三', slots: ['上午', '晚上'] },
  { day: '周四', slots: ['下午', '晚上'] },
  { day: '周五', slots: ['上午'] },
  { day: '周六', slots: [] },
  { day: '周日', slots: ['上午'] }
];

export const studentTasks: Task[] = [
  { id: 'st1', title: '整理并提交实验日志', owner: 'student', due: '今日 18:00', status: 'pending', tag: '记录' },
  { id: 'st2', title: '复现论文实验配置', owner: 'student', due: '明日 12:00', status: 'in-progress', tag: '实验' },
  { id: 'st3', title: '准备组会汇报 PPT', owner: 'student', due: '周五', status: 'pending', tag: '汇报' }
];


