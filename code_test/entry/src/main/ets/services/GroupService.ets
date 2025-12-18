import { GroupModel, CreateGroupParams, UpdateGroupParams } from '../models/GroupModel';

/**
 * 项目组服务 - 单例模式
 */
export class GroupService {
  private static instance: GroupService;
  private groups: GroupModel[] = [];

  private constructor() {
    this.initializeGroups();
  }

  public static getInstance(): GroupService {
    if (!GroupService.instance) {
      GroupService.instance = new GroupService();
    }
    return GroupService.instance;
  }

  private initializeGroups(): void {
    // 初始化默认项目组
    this.groups = [
      { id: 'g1', name: '计算光学', studentIds: ['s1', 's2'] },
      { id: 'g2', name: '量子计算', studentIds: ['s3'] },
      { id: 'g3', name: '机器学习', studentIds: [] }
    ];
  }

  // 获取所有项目组
  public getGroups(): GroupModel[] {
    return this.groups.slice();
  }

  // 根据ID获取项目组
  public getGroupById(id: string): GroupModel | undefined {
    return this.groups.find(g => g.id === id);
  }

  // 获取项目组成员ID列表
  public getGroupStudentIds(groupId: string): string[] {
    const group = this.getGroupById(groupId);
    return group ? group.studentIds.slice() : [];
  }

  // 添加项目组
  public addGroup(params: CreateGroupParams): GroupModel {
    const newGroup: GroupModel = {
      id: `g${Date.now()}`,
      name: params.name,
      studentIds: []
    };
    this.groups.push(newGroup);
    return newGroup;
  }

  // 更新项目组
  public updateGroup(id: string, params: UpdateGroupParams): boolean {
    const group = this.groups.find(g => g.id === id);
    if (!group) {
      return false;
    }
    if (params.name !== undefined) {
      group.name = params.name;
    }
    return true;
  }

  // 删除项目组
  public deleteGroup(id: string): boolean {
    const index = this.groups.findIndex(g => g.id === id);
    if (index === -1) {
      return false;
    }
    this.groups.splice(index, 1);
    return true;
  }

  // 添加学生到项目组
  public addStudentToGroup(groupId: string, studentId: string): boolean {
    const group = this.getGroupById(groupId);
    if (!group) {
      return false;
    }
    if (!group.studentIds.includes(studentId)) {
      group.studentIds.push(studentId);
    }
    return true;
  }

  // 从项目组移除学生
  public removeStudentFromGroup(groupId: string, studentId: string): boolean {
    const group = this.getGroupById(groupId);
    if (!group) {
      return false;
    }
    const index = group.studentIds.indexOf(studentId);
    if (index !== -1) {
      group.studentIds.splice(index, 1);
    }
    return true;
  }

  // 获取学生所属的所有项目组
  public getStudentGroups(studentId: string): GroupModel[] {
    return this.groups.filter(g => g.studentIds.includes(studentId));
  }

  // 获取不在指定项目组的学生ID列表(需配合StudentService使用)
  public getAvailableStudentIds(groupId: string, allStudentIds: string[]): string[] {
    const group = this.getGroupById(groupId);
    if (!group) {
      return allStudentIds.slice();
    }
    return allStudentIds.filter(id => !group.studentIds.includes(id));
  }
}
