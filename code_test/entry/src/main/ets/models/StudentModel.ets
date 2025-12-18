/**
 * 学生数据模型
 */

// 周历时间槽位
export interface DaySlot {
  day: string; // 周一、周二...周日
  slots: string[]; // 上午、下午、晚上
}

export interface StudentModel {
  id: string;
  name: string;
  mentor: string;
  grade: string;
  group: string;
  freeSlots?: DaySlot[]; // 空闲时间(可选)
}



// 学生创建参数接口
export interface CreateStudentParams {
  name: string;
  mentor: string;
  grade: string;
  group: string;
}

// 项目组更新参数接口(已迁移到GroupModel.ets)
export interface UpdateGroupParams {
  name: string;
}
