import { StudentModel, DaySlot } from '../models/StudentModel';
import { GroupModel } from '../models/GroupModel';
import { StudentService } from '../services/StudentService';
import { GroupService } from '../services/GroupService';
import { TaskService } from '../services/TaskService';
import { SelectOption } from '../common/constants/AppConstants';
import { CardComponent } from '../components/base/CardComponent';
import { ModalComponent } from '../components/base/ModalComponent';
import { WeeklyCalendar } from '../components/base/WeeklyCalendar';

/**
 * 学生管理页面 - 完全对齐 origin/Students.tsx
 */
@Component
export struct StudentsPage {
  @State private students: StudentModel[] = [];
  @State private groups: GroupModel[] = [];
  @State private selectedStudentId: string = '';
  @State private selectedGroupId: string = '';

  // 表单数据
  @State private studentName: string = '';
  @State private studentMentor: string = '';
  @State private studentGrade: string = '';
  @State private studentGroup: string = '';
  @State private groupName: string = '';
  @State private taskTitle: string = '';
  @State private taskDueTime: string = '';
  @State private deleteTargetId: string = '';
  @State private deleteGroupId: string = '';

  private studentService: StudentService = StudentService.getInstance();
  private groupService: GroupService = GroupService.getInstance();
  private taskService: TaskService = TaskService.getInstance();

  // Modal 控制器
  private addStudentDialogController?: CustomDialogController;
  private deleteStudentDialogController?: CustomDialogController;
  private assignTaskDialogController?: CustomDialogController;
  private addGroupDialogController?: CustomDialogController;
  private editGroupDialogController?: CustomDialogController;
  private deleteGroupDialogController?: CustomDialogController;

  aboutToAppear(): void {
    this.loadData();
  }

  private loadData(): void {
    this.students = this.studentService.getStudents();
    this.groups = this.groupService.getGroups();

    if (this.students.length > 0 && !this.selectedStudentId) {
      this.selectedStudentId = this.students[0].id;
    }

    if (this.groups.length > 0 && !this.selectedGroupId) {
      this.selectedGroupId = this.groups[0].id;
    }
  }

  // 获取学生所属项目组名称列表
  private getStudentGroups(studentId: string): string[] {
    return this.groups
      .filter(g => g.studentIds.includes(studentId))
      .map(g => g.name);
  }

  // 格式化项目组显示（多个用顿号隔开，过长用...）
  private formatGroupsDisplay(groups: string[], maxLength: number = 20): string {
    const groupsStr = groups.join('、');
    if (groupsStr.length <= maxLength) {
      return groupsStr || '未分组';
    }
    return groupsStr.substring(0, maxLength - 2) + '...';
  }

  private handleAddStudent(): void {
    if (this.studentName && this.studentMentor && this.studentGrade && this.studentGroup) {
      const newStudent = this.studentService.addStudent({
        name: this.studentName,
        mentor: this.studentMentor,
        grade: this.studentGrade,
        group: this.studentGroup
      });
      this.selectedStudentId = newStudent.id;
      this.loadData();
      this.closeAddStudentModal();
    }
  }

  private handleDeleteStudent(): void {
    if (this.deleteTargetId) {
      this.studentService.deleteStudent(this.deleteTargetId);
      if (this.selectedStudentId === this.deleteTargetId) {
        const remaining = this.studentService.getStudents();
        this.selectedStudentId = remaining.length > 0 ? remaining[0].id : '';
      }
      this.loadData();
      this.closeDeleteStudentModal();
    }
  }

  private handleAddGroup(): void {
    if (this.groupName) {
      this.groupService.addGroup({ name: this.groupName });
      this.loadData();
      this.closeAddGroupModal();
    }
  }

  private handleUpdateGroup(): void {
    if (this.selectedGroupId && this.groupName) {
      this.groupService.updateGroup(this.selectedGroupId, { name: this.groupName });
      this.loadData();
      this.closeEditGroupModal();
    }
  }

  private handleDeleteGroup(): void {
    if (this.deleteGroupId) {
      this.groupService.deleteGroup(this.deleteGroupId);
      if (this.selectedGroupId === this.deleteGroupId) {
        const remaining = this.groupService.getGroups();
        this.selectedGroupId = remaining.length > 0 ? remaining[0].id : '';
      }
      this.loadData();
      this.closeDeleteGroupModal();
    }
  }

  private openAddStudentModal(): void {
    this.addStudentDialogController = new CustomDialogController({
      builder: ModalComponent({
        title: '添加学生',
        showFooter: true,
        contentBuilder: () => {
          this.buildAddStudentForm()
        },
        footerBuilder: () => {
          this.buildAddStudentFooter()
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center,
      customStyle: true
    });
    this.addStudentDialogController.open();
  }

  private closeAddStudentModal(): void {
    this.studentName = '';
    this.studentMentor = '';
    this.studentGrade = '';
    this.studentGroup = '';
    if (this.addStudentDialogController) {
      this.addStudentDialogController.close();
    }
  }

  private openDeleteStudentModal(): void {
    this.deleteTargetId = this.selectedStudentId;
    this.deleteStudentDialogController = new CustomDialogController({
      builder: ModalComponent({
        title: '删除学生',
        showFooter: true,
        contentBuilder: () => {
          this.buildDeleteStudentForm()
        },
        footerBuilder: () => {
          this.buildDeleteStudentFooter()
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center,
      customStyle: true
    });
    this.deleteStudentDialogController.open();
  }

  private closeDeleteStudentModal(): void {
    this.deleteTargetId = '';
    if (this.deleteStudentDialogController) {
      this.deleteStudentDialogController.close();
    }
  }

  private openAssignTaskModal(): void {
    this.taskTitle = '';
    this.taskDueTime = '';
    this.assignTaskDialogController = new CustomDialogController({
      builder: ModalComponent({
        title: '分发事务',
        showFooter: true,
        contentBuilder: () => {
          this.buildAssignTaskForm()
        },
        footerBuilder: () => {
          this.buildAssignTaskFooter()
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center,
      customStyle: true
    });
    this.assignTaskDialogController.open();
  }

  private closeAssignTaskModal(): void {
    this.taskTitle = '';
    this.taskDueTime = '';
    if (this.assignTaskDialogController) {
      this.assignTaskDialogController.close();
    }
  }

  private openAddGroupModal(): void {
    this.groupName = '';
    this.addGroupDialogController = new CustomDialogController({
      builder: ModalComponent({
        title: '新建项目组',
        showFooter: true,
        contentBuilder: () => {
          this.buildAddGroupForm()
        },
        footerBuilder: () => {
          this.buildAddGroupFooter()
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center,
      customStyle: true
    });
    this.addGroupDialogController.open();
  }

  private closeAddGroupModal(): void {
    this.groupName = '';
    if (this.addGroupDialogController) {
      this.addGroupDialogController.close();
    }
  }

  private openEditGroupModal(): void {
    const group = this.groupService.getGroupById(this.selectedGroupId);
    if (group) {
      this.groupName = group.name;
      this.editGroupDialogController = new CustomDialogController({
        builder: ModalComponent({
          title: '编辑项目组',
          showFooter: true,
          contentBuilder: () => {
            this.buildEditGroupForm()
          },
          footerBuilder: () => {
            this.buildEditGroupFooter()
          }
        }),
        autoCancel: true,
        alignment: DialogAlignment.Center,
        customStyle: true
      });
      this.editGroupDialogController.open();
    }
  }

  private closeEditGroupModal(): void {
    this.groupName = '';
    if (this.editGroupDialogController) {
      this.editGroupDialogController.close();
    }
  }

  private openDeleteGroupModal(): void {
    this.deleteGroupId = this.selectedGroupId;
    this.deleteGroupDialogController = new CustomDialogController({
      builder: ModalComponent({
        title: '删除项目组',
        showFooter: true,
        contentBuilder: () => {
          this.buildDeleteGroupForm()
        },
        footerBuilder: () => {
          this.buildDeleteGroupFooter()
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center,
      customStyle: true
    });
    this.deleteGroupDialogController.open();
  }

  private closeDeleteGroupModal(): void {
    this.deleteGroupId = '';
    if (this.deleteGroupDialogController) {
      this.deleteGroupDialogController.close();
    }
  }

  @Builder
  private buildAddStudentForm() {
    Column({ space: 12 }) {
      Column({ space: 4 }) {
        Text('姓名 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：张三' })
          .onChange((value: string) => {
            this.studentName = value;
          })
      }

      Column({ space: 4 }) {
        Text('导师 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：Dr. Lee' })
          .onChange((value: string) => {
            this.studentMentor = value;
          })
      }

      Column({ space: 4 }) {
        Text('年级 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：研一' })
          .onChange((value: string) => {
            this.studentGrade = value;
          })
      }

      Column({ space: 4 }) {
        Text('项目组 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：计算光学' })
          .onChange((value: string) => {
            this.studentGroup = value;
          })
      }
    }
    .width('100%')
  }

  @Builder
  private buildAddStudentFooter() {
    Row({ space: 8 }) {
      Button('取消')
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .fontColor('#64748B')
        .borderWidth(1)
        .borderColor('#E2E8F0')
        .onClick(() => {
          this.closeAddStudentModal();
        })

      Button('保存')
        .fontSize(14)
        .backgroundColor('#2563EB')
        .fontColor(Color.White)
        .enabled(!!this.studentName && !!this.studentMentor && !!this.studentGrade && !!this.studentGroup)
        .onClick(() => {
          this.handleAddStudent();
        })
    }
  }

  @Builder
  private buildDeleteStudentForm() {
    Column({ space: 12 }) {
      if (this.deleteTargetId && this.studentService.getStudentById(this.deleteTargetId)) {
        Text(`确认删除学生 "${this.studentService.getStudentById(this.deleteTargetId)?.name}"？`)
          .fontSize(14)
          .fontColor('#334155')
        Text('此操作无法撤销，请谨慎操作。')
          .fontSize(12)
          .fontColor('#64748B')
      }
    }
    .width('100%')
  }

  @Builder
  private buildDeleteStudentFooter() {
    Row({ space: 8 }) {
      Button('取消')
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .fontColor('#64748B')
        .borderWidth(1)
        .borderColor('#E2E8F0')
        .onClick(() => {
          this.closeDeleteStudentModal();
        })

      Button('确认删除')
        .fontSize(14)
        .backgroundColor('#DC2626')
        .fontColor(Color.White)
        .onClick(() => {
          this.handleDeleteStudent();
        })
    }
  }

  @Builder
  private buildAssignTaskForm() {
    Column({ space: 12 }) {
      if (this.selectedStudentId && this.studentService.getStudentById(this.selectedStudentId)) {
        Text(`为当前学生分配任务或待办，后续可接入真实接口。`)
          .fontSize(14)
          .fontColor('#334155')
      }

      Column({ space: 4 }) {
        Text('任务标题')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：完成实验记录' })
          .onChange((value: string) => {
            this.taskTitle = value;
          })
      }

      Column({ space: 4 }) {
        Text('截止时间')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：本周五 18:00' })
          .onChange((value: string) => {
            this.taskDueTime = value;
          })
      }
    }
    .width('100%')
  }

  @Builder
  private buildAssignTaskFooter() {
    Row({ space: 8 }) {
      Button('取消')
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .fontColor('#64748B')
        .borderWidth(1)
        .borderColor('#E2E8F0')
        .onClick(() => {
          this.closeAssignTaskModal();
        })

      Button('确认分发')
        .fontSize(14)
        .backgroundColor('#2563EB')
        .fontColor(Color.White)
        .onClick(() => {
          this.closeAssignTaskModal();
        })
    }
  }

  @Builder
  private buildAddGroupForm() {
    Column({ space: 12 }) {
      Column({ space: 4 }) {
        Text('项目组名称 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：计算光学' })
          .onChange((value: string) => {
            this.groupName = value;
          })
      }
    }
    .width('100%')
  }

  @Builder
  private buildAddGroupFooter() {
    Row({ space: 8 }) {
      Button('取消')
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .fontColor('#64748B')
        .borderWidth(1)
        .borderColor('#E2E8F0')
        .onClick(() => {
          this.closeAddGroupModal();
        })

      Button('保存')
        .fontSize(14)
        .backgroundColor('#2563EB')
        .fontColor(Color.White)
        .enabled(!!this.groupName)
        .onClick(() => {
          this.handleAddGroup();
        })
    }
  }

  @Builder
  private buildEditGroupForm() {
    Column({ space: 12 }) {
      Column({ space: 4 }) {
        Text('项目组名称 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ text: this.groupName })
          .onChange((value: string) => {
            this.groupName = value;
          })
      }
    }
    .width('100%')
  }

  @Builder
  private buildEditGroupFooter() {
    Row({ space: 8 }) {
      Button('取消')
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .fontColor('#64748B')
        .borderWidth(1)
        .borderColor('#E2E8F0')
        .onClick(() => {
          this.closeEditGroupModal();
        })

      Button('保存')
        .fontSize(14)
        .backgroundColor('#2563EB')
        .fontColor(Color.White)
        .enabled(!!this.groupName)
        .onClick(() => {
          this.handleUpdateGroup();
        })
    }
  }

  @Builder
  private buildDeleteGroupForm() {
    Column({ space: 12 }) {
      if (this.deleteGroupId && this.groupService.getGroupById(this.deleteGroupId)) {
        Text(`确认删除项目组 "${this.groupService.getGroupById(this.deleteGroupId)?.name}"？`)
          .fontSize(14)
          .fontColor('#334155')
        Text('此操作无法撤销，组内学生不会被删除，但会从组中移除。')
          .fontSize(12)
          .fontColor('#64748B')
      }
    }
    .width('100%')
  }

  @Builder
  private buildDeleteGroupFooter() {
    Row({ space: 8 }) {
      Button('取消')
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .fontColor('#64748B')
        .borderWidth(1)
        .borderColor('#E2E8F0')
        .onClick(() => {
          this.closeDeleteGroupModal();
        })

      Button('确认删除')
        .fontSize(14)
        .backgroundColor('#DC2626')
        .fontColor(Color.White)
        .onClick(() => {
          this.handleDeleteGroup();
        })
    }
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
      // 项目组管理
      CardComponent({
        title: '项目组管理',
        description: '管理项目组及成员',
        actionBuilder: () => {
          Row({ space: 8 }) {
            Button('删除')
              .fontSize(12)
              .borderWidth(1)
              .borderColor('#E2E8F0')
              .backgroundColor(Color.Transparent)
              .fontColor('#475569')
              .padding({
                left: 8,
                right: 8,
                top: 6,
                bottom: 6
              })
              .enabled(!!this.selectedGroupId)
              .onClick(() => {
                this.openDeleteGroupModal();
              })

            Button('编辑')
              .fontSize(12)
              .borderWidth(1)
              .borderColor('#BFDBFE')
              .backgroundColor('#EFF6FF')
              .fontColor('#1D4ED8')
              .padding({
                left: 8,
                right: 8,
                top: 6,
                bottom: 6
              })
              .enabled(!!this.selectedGroupId)
              .onClick(() => {
                this.openEditGroupModal();
              })

            Button('新建')
              .fontSize(12)
              .backgroundColor('#2563EB')
              .fontColor(Color.White)
              .padding({
                left: 8,
                right: 8,
                top: 6,
                bottom: 6
              })
              .onClick(() => {
                this.openAddGroupModal();
              })
          }
        },
        contentBuilder: () => {
          Column({ space: 12 }) {
            // 项目组列表
            Column() {
              Scroll() {
                Column() {
                  if (this.groups.length === 0) {
                    Text('暂无项目组')
                      .fontSize(14)
                      .fontColor('#64748B')
                      .width('100%')
                      .textAlign(TextAlign.Center)
                      .padding(32)
                  } else {
                    ForEach(this.groups, (group: GroupModel) => {
                      Row() {
                        Text(group.name)
                          .fontSize(14)
                          .fontWeight(FontWeight.Bold)
                          .fontColor(group.id === this.selectedGroupId ? '#1D4ED8' : '#1E293B')
                          .layoutWeight(1)
                        Text(`${group.studentIds.length} 人`)
                          .fontSize(12)
                          .fontColor('#64748B')
                      }
                      .width('100%')
                      .padding(12)
                      .backgroundColor(group.id === this.selectedGroupId ? '#EFF6FF' : Color.White)
                      .onClick(() => {
                        this.selectedGroupId = group.id;
                      })
                    }, (group: GroupModel) => group.id)
                  }
                }
              }
              .height(192)
              .width('100%')
              .scrollBar(BarState.Auto)
              .border({ width: 1, color: '#E2E8F0' })
              .borderRadius(12)
            }

            // 组内成员管理
            if (this.selectedGroupId) {
              Column({ space: 8 }) {
                Row() {
                  Text('组内成员')
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#1E293B')
                    .layoutWeight(1)
                  Text(`${this.groupService.getGroupStudentIds(this.selectedGroupId).length} / ${this.students.length}`)
                    .fontSize(12)
                    .fontColor('#64748B')
                }
                .width('100%')

                Column() {
                  Scroll() {
                    Column({ space: 4 }) {
                      if (this.groupService.getGroupStudentIds(this.selectedGroupId).length === 0) {
                        Text('暂无成员')
                          .fontSize(12)
                          .fontColor('#64748B')
                          .width('100%')
                          .textAlign(TextAlign.Center)
                          .padding(8)
                      } else {
                        ForEach(this.groupService.getGroupStudentIds(this.selectedGroupId), (studentId: string) => {
                          if (this.studentService.getStudentById(studentId)) {
                            Row() {
                              Text(this.studentService.getStudentById(studentId)!.name)
                                .fontSize(12)
                                .fontColor('#1E293B')
                                .layoutWeight(1)
                              Button('移除')
                                .fontSize(11)
                                .backgroundColor(Color.Transparent)
                                .fontColor('#DC2626')
                                .padding({
                                  left: 6,
                                  right: 6,
                                  top: 2,
                                  bottom: 2
                                })
                                .onClick(() => {
                                  this.groupService.removeStudentFromGroup(this.selectedGroupId, studentId);
                                  this.loadData();
                                })
                            }
                            .width('100%')
                            .padding(6)
                            .backgroundColor(Color.White)
                            .borderRadius(8)
                            .border({ width: 1, color: '#E2E8F0' })
                          }
                        }, (studentId: string) => studentId)
                      }
                    }
                  }
                  .height(128)
                  .width('100%')
                  .scrollBar(BarState.Auto)
                }

                if (this.groupService.getAvailableStudentIds(this.selectedGroupId, this.students.map(s => s.id)).length > 0) {
                  Select(this.groupService.getAvailableStudentIds(this.selectedGroupId, this.students.map(s => s.id))
                    .map((id): SelectOption => {
                      return { value: this.studentService.getStudentById(id)?.name || id };
                    }))
                    .value('添加成员...')
                    .width('100%')
                    .borderRadius(8)
                    .border({ width: 1, color: '#E2E8F0' })
                    .onSelect((index: number) => {
                      this.groupService.addStudentToGroup(this.selectedGroupId, 
                        this.groupService.getAvailableStudentIds(this.selectedGroupId, this.students.map(s => s.id))[index]);
                      this.loadData();
                    })
                }
              }
            }
          }
        }
      })

      // 学生列表
      CardComponent({
        title: '学生列表',
        description: '可筛选、管理学生信息',
        actionBuilder: () => {
          Row({ space: 8 }) {
            Button('删除学生')
              .fontSize(14)
              .borderWidth(1)
              .borderColor('#E2E8F0')
              .backgroundColor(Color.Transparent)
              .fontColor('#475569')
              .padding({
                left: 12,
                right: 12,
                top: 8,
                bottom: 8
              })
              .onClick(() => {
                this.openDeleteStudentModal();
              })

            Button('添加学生')
              .fontSize(14)
              .backgroundColor('#2563EB')
              .fontColor(Color.White)
              .padding({
                left: 12,
                right: 12,
                top: 8,
                bottom: 8
              })
              .onClick(() => {
                this.openAddStudentModal();
              })
          }
        },
        contentBuilder: () => {
          Column() {
            Scroll() {
              Column() {
                if (this.students.length === 0) {
                  Text('暂无学生数据')
                    .fontSize(14)
                    .fontColor('#64748B')
                    .width('100%')
                    .textAlign(TextAlign.Center)
                    .padding(32)
                } else {
                  ForEach(this.students, (student: StudentModel) => {
                    Row() {
                      Column({ space: 4 }) {
                        Text(student.name)
                          .fontSize(14)
                          .fontWeight(FontWeight.Bold)
                          .fontColor('#1E293B')
                        Row({ space: 8 }) {
                          Text(`导师：${student.mentor}`)
                            .fontSize(12)
                            .fontColor('#64748B')
                          Text(`年级：${student.grade}`)
                            .fontSize(12)
                            .fontColor('#64748B')
                          Text(`组：${this.formatGroupsDisplay(this.getStudentGroups(student.id), 15)}`)
                            .fontSize(12)
                            .fontColor('#64748B')
                        }
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                    }
                    .width('100%')
                    .padding(12)
                    .backgroundColor(student.id === this.selectedStudentId ? '#EFF6FF' : Color.White)
                    .onClick(() => {
                      this.selectedStudentId = student.id;
                    })
                  }, (student: StudentModel) => student.id)
                }
              }
            }
            .height(384)
            .width('100%')
            .scrollBar(BarState.Auto)
            .border({ width: 1, color: '#E2E8F0' })
            .borderRadius(12)
          }
        }
      })

      // 学生详情
      if (this.selectedStudentId && this.studentService.getStudentById(this.selectedStudentId)) {
        CardComponent({
          title: '学生详情',
          description: this.studentService.getStudentById(this.selectedStudentId)!.name,
          actionBuilder: () => {
            Row() {
              Button('分发事务')
                .fontSize(12)
                .borderWidth(1)
                .borderColor('#BFDBFE')
                .backgroundColor('#EFF6FF')
                .fontColor('#1D4ED8')
                .padding({
                  left: 12,
                  right: 12,
                  top: 8,
                  bottom: 8
                })
                .onClick(() => {
                  this.openAssignTaskModal();
                })
            }
          },
          contentBuilder: () => {
            Column({ space: 8 }) {
              Text(`导师：${this.studentService.getStudentById(this.selectedStudentId)!.mentor}`)
                .fontSize(14)
                .fontColor('#334155')
              Text(`年级：${this.studentService.getStudentById(this.selectedStudentId)!.grade}`)
                .fontSize(14)
                .fontColor('#334155')
              Text(`项目组：${this.getStudentGroups(this.selectedStudentId).join('、') || '未分组'}`)
                .fontSize(14)
                .fontColor('#334155')

              Column({ space: 8 }) {
                Row() {
                  Text('空闲时间（周历）')
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#1E293B')
                    .layoutWeight(1)
                  Text('只读')
                    .fontSize(12)
                    .fontColor('#64748B')
                }
                .width('100%')

                WeeklyCalendar({
                  data: this.studentService.getStudentFreeSlots(this.selectedStudentId),
                  editable: false
                })
              }
              .width('100%')
              .padding({ top: 8 })
            }
          }
        })
      }
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8FAFC')
  }
}
