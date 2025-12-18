import { TaskModel, TaskStatus, TaskTag, AssignedTask } from '../models/TaskModel';
import { TaskService } from '../services/TaskService';
import { StudentService } from '../services/StudentService';
import { GroupService } from '../services/GroupService';
import { AppConstants, SelectOption } from '../common/constants/AppConstants';
import { DateUtils } from '../common/utils/DateUtils';
import { CardComponent } from '../components/base/CardComponent';
import { ModalComponent } from '../components/base/ModalComponent';

/**
 * Dashboard页面 - 完全对齐 origin/Dashboard.tsx
 */
@Component
export struct DashboardPage {
  @Prop currentRole: string = AppConstants.ROLE_TEACHER;
  @State private selectedStudentId: string = 's1';
  @State private tasks: TaskModel[] = [];
  @State private studentTasks: AssignedTask[] = [];
  @State private statusFilter: string = 'all';

  // 表单数据
  @State private newTaskTitle: string = '';
  @State private newTaskDue: string = '';
  @State private newTaskTag: string = '';

  @State private distributeGroupId: string = '';
  @State private distributeTitle: string = '';
  @State private distributeDue: string = '';
  @State private distributeTag: string = '';

  // Modal 控制器
  private newTaskDialogController?: CustomDialogController;
  private distributeTaskDialogController?: CustomDialogController;

  private taskService: TaskService = TaskService.getInstance();
  private studentService: StudentService = StudentService.getInstance();
  private groupService: GroupService = GroupService.getInstance();

  aboutToAppear(): void {
    this.loadData();
  }

  private loadData(): void {
    if (this.currentRole === AppConstants.ROLE_TEACHER) {
      this.tasks = this.taskService.getSortedTasks('teacher');
    } else {
      this.tasks = this.taskService.getSortedTasks();
      this.studentTasks = this.taskService.getStudentTasks(this.selectedStudentId);
    }
  }

  private getGroupMemberCount(groupId: string): number {
    return this.studentService.getGroupStudents(groupId).length;
  }

  private handleNewTask(): void {
    if (this.newTaskTitle && this.newTaskDue && this.newTaskTag) {
      const formattedDue = DateUtils.formatDateTime(this.newTaskDue);
      this.taskService.addTask({
        title: this.newTaskTitle,
        due: formattedDue,
        tag: this.newTaskTag as TaskTag,
        owner: 'teacher'
      });
      this.loadData();
      this.closeNewTaskModal();
    }
  }

  private handleDistributeTask(): void {
    if (this.distributeGroupId && this.distributeTitle && this.distributeDue && this.distributeTag) {
      const formattedDue = DateUtils.formatDateTime(this.distributeDue);
      const groupStudents = this.studentService.getGroupStudents(this.distributeGroupId);

      groupStudents.forEach(student => {
        this.taskService.addTask({
          title: this.distributeTitle,
          due: formattedDue,
          tag: this.distributeTag as TaskTag,
          owner: 'student'
        });
      });

      this.loadData();
      this.closeDistributeModal();
    }
  }

  private openNewTaskModal(): void {
    this.newTaskDialogController = new CustomDialogController({
      builder: ModalComponent({
        title: '新建待办事项',
        showFooter: true,
        contentBuilder: () => {
          this.buildNewTaskForm()
        },
        footerBuilder: () => {
          this.buildNewTaskFooter()
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center,
      customStyle: true
    });
    this.newTaskDialogController.open();
  }

  private closeNewTaskModal(): void {
    this.newTaskTitle = '';
    this.newTaskDue = '';
    this.newTaskTag = '';
    if (this.newTaskDialogController) {
      this.newTaskDialogController.close();
    }
  }

  private openDistributeModal(): void {
    this.distributeTaskDialogController = new CustomDialogController({
      builder: ModalComponent({
        title: '快速分发事务',
        showFooter: true,
        contentBuilder: () => {
          this.buildDistributeForm()
        },
        footerBuilder: () => {
          this.buildDistributeFooter()
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center,
      customStyle: true
    });
    this.distributeTaskDialogController.open();
  }

  private closeDistributeModal(): void {
    this.distributeGroupId = '';
    this.distributeTitle = '';
    this.distributeDue = '';
    this.distributeTag = '';
    if (this.distributeTaskDialogController) {
      this.distributeTaskDialogController.close();
    }
  }

  @Builder
  private buildNewTaskForm() {
    Column({ space: 12 }) {
      Column({ space: 4 }) {
        Text('事务内容 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：审核学生周报' })
          .fontSize(14)
          .onChange((value: string) => {
            this.newTaskTitle = value;
          })
      }

      Column({ space: 4 }) {
        Text('进行时间 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: 'YYYY-MM-DD HH:mm' })
          .type(InputType.Normal)
          .fontSize(14)
          .onChange((value: string) => {
            this.newTaskDue = value;
          })
      }

      Column({ space: 4 }) {
        Text('标签 *')
          .fontSize(12)
          .fontColor('#64748B')
        Select(AppConstants.TASK_TAG_OPTIONS.map((tag: string): SelectOption => {
          return { value: tag };
        }))
          .value('请选择标签')
          .onSelect((index: number) => {
            this.newTaskTag = AppConstants.TASK_TAG_OPTIONS[index];
          })
      }
    }
    .width('100%')
  }

  @Builder
  private buildNewTaskFooter() {
    Row({ space: 8 }) {
      Button('取消')
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .fontColor('#64748B')
        .borderWidth(1)
        .borderColor('#E2E8F0')
        .onClick(() => {
          this.closeNewTaskModal();
        })

      Button('保存')
        .fontSize(14)
        .backgroundColor('#2563EB')
        .fontColor(Color.White)
        .enabled(!!this.newTaskTitle && !!this.newTaskDue && !!this.newTaskTag)
        .onClick(() => {
          this.handleNewTask();
        })
    }
  }

  @Builder
  private buildDistributeForm() {
    Column({ space: 12 }) {
      Column({ space: 4 }) {
        Text('选择项目组 *')
          .fontSize(12)
          .fontColor('#64748B')
        Select(this.groupService.getGroups().map((g): SelectOption => {
          const memberCount = this.getGroupMemberCount(g.id);
          return { value: `${g.name} (${memberCount}人)` };
        }))
          .value('请选择项目组')
          .onSelect((index: number) => {
            const groups = this.groupService.getGroups();
            this.distributeGroupId = groups[index].id;
          })
      }

      Column({ space: 4 }) {
        Text('事务内容 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：完成实验记录' })
          .fontSize(14)
          .onChange((value: string) => {
            this.distributeTitle = value;
          })
      }

      Column({ space: 4 }) {
        Text('截止时间 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: 'YYYY-MM-DD HH:mm' })
          .type(InputType.Normal)
          .fontSize(14)
          .onChange((value: string) => {
            this.distributeDue = value;
          })
      }

      Column({ space: 4 }) {
        Text('标签 *')
          .fontSize(12)
          .fontColor('#64748B')
        Select(AppConstants.TASK_TAG_OPTIONS.map((tag: string): SelectOption => {
          return { value: tag };
        }))
          .value('请选择标签')
          .onSelect((index: number) => {
            this.distributeTag = AppConstants.TASK_TAG_OPTIONS[index];
          })
      }

      if (this.distributeGroupId) {
        if (this.groupService.getGroupById(this.distributeGroupId)) {
          Column() {
            Text(`将向 ${this.groupService.getGroupById(this.distributeGroupId)?.name} 组内的 ${this.getGroupMemberCount(this.distributeGroupId)} 名学生分发此事务`)
              .fontSize(12)
              .fontColor('#1D4ED8')
              .fontWeight(FontWeight.Bold)
          }
          .width('100%')
          .padding(8)
          .backgroundColor('#DBEAFE')
          .borderRadius(8)
        }
      }
    }
    .width('100%')
  }

  @Builder
  private buildDistributeFooter() {
    Row({ space: 8 }) {
      Button('取消')
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .fontColor('#64748B')
        .borderWidth(1)
        .borderColor('#E2E8F0')
        .onClick(() => {
          this.closeDistributeModal();
        })

      Button('确认分发')
        .fontSize(14)
        .backgroundColor('#2563EB')
        .fontColor(Color.White)
        .enabled(!!this.distributeGroupId && !!this.distributeTitle && !!this.distributeDue && !!this.distributeTag)
        .onClick(() => {
          this.handleDistributeTask();
        })
    }
  }

  @Builder
  private buildTaskItem(task: TaskModel) {
    Row() {
      Column({ space: 4 }) {
        Text(task.title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E293B')
        Text(task.due)
          .fontSize(12)
          .fontColor('#64748B')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Row({ space: 8 }) {
        if (task.tag) {
          Text(task.tag)
            .fontSize(12)
            .fontColor('#64748B')
            .padding({
              left: 8,
              right: 8,
              top: 4,
              bottom: 4
            })
            .backgroundColor('#F1F5F9')
            .borderRadius(12)
        }

        Select(AppConstants.TASK_STATUS_OPTIONS.map((opt): SelectOption => {
          return { value: opt.label };
        }))
          .value(AppConstants.TASK_STATUS_OPTIONS.find(opt => opt.value === task.status)?.label || '待处理')
          .onSelect((index: number) => {
            this.taskService.updateTaskStatus(task.id,
              AppConstants.TASK_STATUS_OPTIONS[index].value as TaskStatus);
            this.loadData();
          })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .border({ width: 1, color: '#F1F5F9' })
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
      // 今日待办事项
      CardComponent({
        title: '今日待办事项',
        description: '优先处理到期任务',
        actionBuilder: () => {
          Row({ space: 8 }) {
            Select([{ value: '全部' }, ...AppConstants.TASK_STATUS_OPTIONS.map((opt): SelectOption => {
              return { value: opt.label };
            })])
              .value('全部')
              .height(32)
              .borderRadius(8)
              .border({ width: 1, color: '#E2E8F0' })
              .onSelect((index: number) => {
                if (index === 0) {
                  this.statusFilter = 'all';
                } else {
                  this.statusFilter = AppConstants.TASK_STATUS_OPTIONS[index - 1].value;
                }
                this.loadData();
              })

            Button('新建')
              .fontSize(12)
              .backgroundColor('#2563EB')
              .fontColor(Color.White)
              .padding({
                left: 12,
                right: 12,
                top: 6,
                bottom: 6
              })
              .onClick(() => {
                this.openNewTaskModal();
              })
          }
        },
        contentBuilder: () => {
          Column({ space: 8 }) {
            if (this.tasks.length === 0) {
              Text('暂无待办事项')
                .fontSize(12)
                .fontColor('#94A3B8')
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding(16)
            } else {
              ForEach(this.tasks, (task: TaskModel) => {
                this.buildTaskItem(task)
              }, (task: TaskModel) => task.id)
            }
          }
        }
      })

      // 教师端：快速分发事务
      if (this.currentRole === AppConstants.ROLE_TEACHER) {
        CardComponent({
          title: '快速分发事务',
          description: '向项目组批量分发任务',
          actionBuilder: () => {
            Row() {
              Button('分发')
                .fontSize(12)
                .backgroundColor('#2563EB')
                .fontColor(Color.White)
                .padding({
                  left: 12,
                  right: 12,
                  top: 6,
                  bottom: 6
                })
                .onClick(() => {
                  this.openDistributeModal();
                })
            }
          },
          contentBuilder: () => {
            Column() {
              Text('点击分发按钮选择项目组并创建事务')
                .fontSize(12)
                .fontColor('#64748B')
            }
          }
        })
      }

      // 学生端：我收到的事务
      if (this.currentRole === AppConstants.ROLE_STUDENT) {
        CardComponent({
          title: '我收到的事务',
          description: '教师分发的任务',
          actionBuilder: () => {
            Row() {
              Text('同步')
                .fontSize(12)
                .fontColor('#2563EB')
            }
          },
          contentBuilder: () => {
            Column({ space: 8 }) {
              if (this.studentTasks.length === 0) {
                Text('暂无收到的事务')
                  .fontSize(12)
                  .fontColor('#94A3B8')
                  .width('100%')
                  .textAlign(TextAlign.Center)
                  .padding(16)
              } else {
                ForEach(this.studentTasks, (task: TaskModel) => {
                  Row() {
                    Column({ space: 4 }) {
                      Text(task.title)
                        .fontSize(14)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#1E293B')
                      Text(`截止：${task.due}`)
                        .fontSize(12)
                        .fontColor('#64748B')
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)

                    Row({ space: 8 }) {
                      if (task.tag) {
                        Text(task.tag)
                          .fontSize(12)
                          .fontColor('#64748B')
                          .padding({
                            left: 8,
                            right: 8,
                            top: 4,
                            bottom: 4
                          })
                          .backgroundColor('#F1F5F9')
                          .borderRadius(12)
                      }

                      Select(AppConstants.TASK_STATUS_OPTIONS.map((opt): SelectOption => {
                        return { value: opt.label };
                      }))
                        .value(AppConstants.TASK_STATUS_OPTIONS.find(opt => opt.value === task.status)?.label || '待处理')
                        .onSelect((index: number) => {
                          this.taskService.updateTaskStatus(task.id,
                            AppConstants.TASK_STATUS_OPTIONS[index].value as TaskStatus);
                          this.loadData();
                        })
                    }
                  }
                  .width('100%')
                  .padding(12)
                  .backgroundColor(Color.White)
                  .borderRadius(12)
                  .border({ width: 1, color: '#F1F5F9' })
                }, (task: TaskModel) => task.id)
              }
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

