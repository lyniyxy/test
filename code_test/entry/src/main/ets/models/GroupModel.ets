/**
 * 项目组模型
 */

export interface GroupModel {
  id: string;
  name: string;
  studentIds: string[]; // 组内学生ID列表
}

/**
 * 创建项目组参数
 */
export interface CreateGroupParams {
  name: string;
}

/**
 * 更新项目组参数
 */
export interface UpdateGroupParams {
  name?: string;
}
