import { StudentModel, CreateStudentParams, DaySlot } from '../models/StudentModel';
import { GroupModel, CreateGroupParams, UpdateGroupParams } from '../models/GroupModel';
import { MockData } from './data/MockData';
import { DateUtils } from '../common/utils/DateUtils';

/**
 * 学生管理服务(单例模式)
 */
export class StudentService {
  private static instance: StudentService;
  private students: StudentModel[] = [];
  private groups: GroupModel[] = [];
  
  private constructor() {
    // ArkTS不支持spread操作符,使用slice()复制数组
    this.students = MockData.INITIAL_STUDENTS.slice();
    this.groups = MockData.INITIAL_GROUPS.slice();
  }
  
  public static getInstance(): StudentService {
    if (!StudentService.instance) {
      StudentService.instance = new StudentService();
    }
    return StudentService.instance;
  }
  
  // 学生管理
  public getStudents(): StudentModel[] {
    return this.students.slice();
  }
  
  public getStudentById(id: string): StudentModel | undefined {
    return this.students.find(s => s.id === id);
  }
  
  public addStudent(studentData: CreateStudentParams): StudentModel {
    const newStudent: StudentModel = {
      id: DateUtils.generateId(),
      name: studentData.name,
      mentor: studentData.mentor,
      grade: studentData.grade,
      group: studentData.group
    };
    this.students.push(newStudent);
    this.updateStudentGroupField(newStudent.id);
    return newStudent;
  }
  
  public deleteStudent(id: string): void {
    this.students = this.students.filter(s => s.id !== id);
    // 同时从所有组中移除该学生
    this.groups.forEach(group => {
      group.studentIds = group.studentIds.filter(sid => sid !== id);
    });
    this.updateStudentGroupField(id);
  }
  
  // 项目组管理
  public getGroups(): GroupModel[] {
    return this.groups.slice();
  }
  
  public addGroup(name: string): GroupModel {
    const newGroup: GroupModel = {
      id: DateUtils.generateId(),
      name,
      studentIds: []
    };
    this.groups.push(newGroup);
    return newGroup;
  }
  
  public updateGroup(groupId: string, data: UpdateGroupParams): void {
    const group = this.groups.find(g => g.id === groupId);
    if (group && data.name !== undefined) {
      group.name = data.name;
      group.studentIds.forEach(studentId => this.updateStudentGroupField(studentId));
    }
  }
  
  public deleteGroup(groupId: string): void {
    const removedGroup = this.groups.find(g => g.id === groupId);
    this.groups = this.groups.filter(g => g.id !== groupId);
    if (removedGroup) {
      removedGroup.studentIds.forEach(studentId => this.updateStudentGroupField(studentId));
    }
  }
  
  public addStudentToGroup(groupId: string, studentId: string): void {
    const group = this.groups.find(g => g.id === groupId);
    if (group && !group.studentIds.includes(studentId)) {
      group.studentIds.push(studentId);
      this.updateStudentGroupField(studentId);
    }
  }
  
  public removeStudentFromGroup(groupId: string, studentId: string): void {
    const group = this.groups.find(g => g.id === groupId);
    if (group) {
      group.studentIds = group.studentIds.filter(id => id !== studentId);
      this.updateStudentGroupField(studentId);
    }
  }
  
  public getGroupStudents(groupId: string): StudentModel[] {
    const group = this.groups.find(g => g.id === groupId);
    if (!group) return [];
    return this.students.filter(s => group.studentIds.includes(s.id));
  }

  // 获取学生所属项目组名称列表
  public getStudentGroupNames(studentId: string): string[] {
    return this.groups
      .filter(g => g.studentIds.includes(studentId))
      .map(g => g.name);
  }

  // 同步学生模型中的 group 字段（顿号分隔）
  private updateStudentGroupField(studentId: string): void {
    const student = this.students.find(s => s.id === studentId);
    if (!student) {
      return;
    }
    const names = this.getStudentGroupNames(studentId);
    student.group = names.length ? names.join('、') : '未分组';
  }
  
  // 获取学生空闲时间槽
  public getStudentFreeSlots(studentId: string): DaySlot[] {
    const student = this.getStudentById(studentId);
    if (!student || !student.freeSlots) {
      // 返回默认空时间表
      return [
        { day: '周一', slots: [] },
        { day: '周二', slots: [] },
        { day: '周三', slots: [] },
        { day: '周四', slots: [] },
        { day: '周五', slots: [] },
        { day: '周六', slots: [] },
        { day: '周日', slots: [] }
      ];
    }
    return student.freeSlots.slice();
  }

  // 更新学生空闲时间
  public updateStudentFreeSlots(studentId: string, freeSlots: DaySlot[]): boolean {
    const student = this.students.find(s => s.id === studentId);
    if (!student) {
      return false;
    }
    student.freeSlots = freeSlots.slice();
    return true;
  }
}
