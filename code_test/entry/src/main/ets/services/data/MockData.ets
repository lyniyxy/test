import { TaskModel, TaskStatus } from '../../models/TaskModel';
import { StudentModel, DaySlot } from '../../models/StudentModel';
import { GroupModel } from '../../models/GroupModel';
import { AssetModel } from '../../models/AssetModel';

/**
 * Mock数据
 */
export class MockData {
  // 初始任务数据
  static readonly INITIAL_TASKS: TaskModel[] = [
    { id: 't1', title: '审核学生周报', owner: 'teacher', due: '今日 15:00', status: TaskStatus.PENDING, tag: '审核' },
    { id: 't2', title: '实验室安全检查', owner: 'teacher', due: '今日 17:30', status: TaskStatus.IN_PROGRESS, tag: '其他' },
    { id: 't3', title: '提交设备采购清单', owner: 'teacher', due: '今日 20:00', status: TaskStatus.PENDING, tag: '资产' }
  ];
  
  // 初始学生数据
  static readonly INITIAL_STUDENTS: StudentModel[] = [
    { id: 's1', name: 'Alice Chen', mentor: 'Dr. Lee', grade: '研一', group: '计算光学', freeSlots: [
        { day: '周一', slots: ['上午'] },
        { day: '周二', slots: [] },
        { day: '周三', slots: ['下午'] },
        { day: '周四', slots: [] },
        { day: '周五', slots: [] },
        { day: '周六', slots: ['上午', '下午'] },
        { day: '周日', slots: ['上午', '下午', '晚上'] }
      ]
    },
    { id: 's2', name: 'Brian Wu', mentor: 'Dr. Lee', grade: '研二', group: '智能感知', freeSlots: [
        { day: '周一', slots: ['上午', '下午'] },
        { day: '周二', slots: ['下午'] },
        { day: '周三', slots: ['上午', '晚上'] },
        { day: '周四', slots: ['下午', '晚上'] },
        { day: '周五', slots: ['上午'] },
        { day: '周六', slots: [] },
        { day: '周日', slots: ['上午'] }
      ]
    },
    { id: 's3', name: 'Cathy Lin', mentor: 'Dr. Wang', grade: '研三', group: '机器人', freeSlots: [
        { day: '周一', slots: [] },
        { day: '周二', slots: ['上午'] },
        { day: '周三', slots: [] },
        { day: '周四', slots: ['下午'] },
        { day: '周五', slots: ['晚上'] },
        { day: '周六', slots: ['上午', '下午'] },
        { day: '周日', slots: ['上午', '下午'] }
      ]
    },
    { id: 's4', name: 'Daniel Zhang', mentor: 'Dr. Lee', grade: '研二', group: '智能感知' },
    { id: 's5', name: 'Emily Sun', mentor: 'Dr. Wang', grade: '研一', group: '机器人' }
  ];
  
  // 初始项目组数据
  static readonly INITIAL_GROUPS: GroupModel[] = [
    { id: 'g1', name: '计算光学', studentIds: ['s1'] },
    { id: 'g2', name: '智能感知', studentIds: ['s2', 's4'] },
    { id: 'g3', name: '机器人', studentIds: ['s3', 's5'] }
  ];
  
  // 初始资产数据
  static readonly INITIAL_ASSETS: AssetModel[] = [
    {
      id: 'a1',
      name: '3D 打印机',
      price: '¥18,000',
      purchasedAt: '2024-08-15',
      model: 'Creality Ender-3 V2',
      purchaser: 'Dr. Lee'
    },
    {
      id: 'a2',
      name: '高性能工作站',
      price: '¥26,000',
      purchasedAt: '2024-10-02',
      model: 'Dell Precision 7960',
      purchaser: 'Dr. Wang'
    }
  ];

}
