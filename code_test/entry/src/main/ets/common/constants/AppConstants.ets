/**
 * 应用常量定义
 */

// 状态选项接口
export interface StatusOption {
  value: string;
  label: string;
}

// Select组件选项接口
export interface SelectOption {
  value: string;
}

export class AppConstants {
  // 日志标签
  static readonly LOG_TAG: string = 'LabManager';
  static readonly LOG_DOMAIN: number = 0x0001;
  
  // 角色类型
  static readonly ROLE_TEACHER: string = 'teacher';
  static readonly ROLE_STUDENT: string = 'student';
  
  // 任务状态选项
  static readonly TASK_STATUS_OPTIONS: StatusOption[] = [
    { value: 'pending', label: '待处理' } as StatusOption,
    { value: 'in-progress', label: '进行中' } as StatusOption,
    { value: 'done', label: '已完成' } as StatusOption
  ];
  
  // 任务标签选项
  static readonly TASK_TAG_OPTIONS: string[] = ['审核', '学习', '资产', '会议', '其他'];
  
  // 时间槽选项
  static readonly TIME_SLOTS: string[] = ['上午', '下午', '晚上'];
  
  // 周几选项
  static readonly WEEKDAYS: string[] = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
}
