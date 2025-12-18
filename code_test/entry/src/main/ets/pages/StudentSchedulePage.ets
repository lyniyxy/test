import { DaySlot } from '../models/StudentModel';
import { StudentService } from '../services/StudentService';
import { CardComponent } from '../components/base/CardComponent';
import { WeeklyCalendar } from '../components/base/WeeklyCalendar';

/**
 * 学生端 - 空闲时间设置页面 - 完全对齐 origin/StudentView.tsx
 */
@Component
export struct StudentSchedulePage {
  @State private selectedStudentId: string = 's1'; // 默认学生ID
  @State private freeSlots: DaySlot[] = [];

  private studentService: StudentService = StudentService.getInstance();

  aboutToAppear(): void {
    this.loadData();
  }

  private loadData(): void {
    const slots = this.studentService.getStudentFreeSlots(this.selectedStudentId);
    this.freeSlots = slots ? slots : [];
  }

  // 切换时间槽状态
  private handleToggleSlot(day: string, slot: string): void {
    const dayIndex = this.freeSlots.findIndex(item => item.day === day);

    if (dayIndex !== -1) {
      const slotIndex = this.freeSlots[dayIndex].slots.indexOf(slot);
      if (slotIndex !== -1) {
        // 该时段已存在,移除
        this.freeSlots[dayIndex].slots.splice(slotIndex, 1);
      } else {
        // 该时段不存在,添加
        this.freeSlots[dayIndex].slots.push(slot);
      }
    } else {
      // day不存在,创建新的
      this.freeSlots.push({ day: day, slots: [slot] });
    }

    // 更新到服务层
    this.studentService.updateStudentFreeSlots(this.selectedStudentId, this.freeSlots);

    // 刷新数据
    this.loadData();
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
      CardComponent({
        title: '设置我的空闲时间',
        description: '点击格子以切换空闲时段',
        contentBuilder: () => {
          Column() {
            WeeklyCalendar({
              data: this.freeSlots,
              editable: true,
              onToggle: (day: string, slot: string) => {
                this.handleToggleSlot(day, slot);
              }
            })
          }
        }
      })
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8FAFC')
  }
}
