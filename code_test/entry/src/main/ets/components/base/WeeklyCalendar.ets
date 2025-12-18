import { DaySlot } from '../../models/StudentModel';

/**
 * 周历组件 - 显示和编辑学生空闲时间
 */

// 默认空 Builder 函数
@Builder function EmptyBuilder() {}

interface WeeklyCalendarProps {
  data: DaySlot[];
  editable?: boolean;
  onToggle?: (day: string, slot: string) => void;
}

@Component
export struct WeeklyCalendar {
  @Prop data: DaySlot[] = [];
  @Prop editable: boolean = false;
  @Prop onToggle: ((day: string, slot: string) => void) | null = null;

  private readonly SLOT_ORDER: string[] = ['上午', '下午', '晚上'];
  private readonly DAY_ORDER: string[] = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];

  // 检查某个时间槽是否被选中
  private getCellState(day: string, slot: string): boolean {
    const dayData = this.data.find(item => item.day === day);
    return dayData ? dayData.slots.includes(slot) : false;
  }

  // 切换时间槽状态
  private handleToggle(day: string, slot: string): void {
    if (!this.editable || !this.onToggle) {
      return;
    }
    this.onToggle(day, slot);
  }

  // 构建表头
  @Builder
  private buildHeader() {
    Row() {
      // 第一列:时间标签
      Text('时间')
        .width('80vp')
        .fontSize(12)
        .fontColor('#64748B')
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .backgroundColor('#F8FAFC')

      // 星期列
      ForEach(this.DAY_ORDER, (day: string) => {
        Text(day)
          .layoutWeight(1)
          .fontSize(12)
          .fontColor('#64748B')
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .padding({ left: 4, right: 4, top: 8, bottom: 8 })
          .backgroundColor('#F8FAFC')
      }, (day: string) => day)
    }
    .width('100%')
  }

  // 构建时间槽行
  @Builder
  private buildSlotRow(slot: string) {
    Row() {
      // 时间槽标签
      Text(slot)
        .width('80vp')
        .fontSize(13)
        .fontColor('#334155')
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .padding({ left: 12, right: 12, top: 12, bottom: 12 })
        .backgroundColor('#F8FAFC')

      // 每天的状态格子
      ForEach(this.DAY_ORDER, (day: string) => {
        this.buildCell(day, slot)
      }, (day: string) => `${day}-${slot}`)
    }
    .width('100%')
    .border({ width: { top: 1 }, color: '#E2E8F0' })
  }

  // 构建单个单元格
  @Builder
  private buildCell(day: string, slot: string) {
    Column() {
      Text(this.getCellState(day, slot) ? '空闲' : (this.editable ? '点击' : '—'))
        .layoutWeight(1)
        .fontSize(11)
        .fontColor(this.getCellState(day, slot) ? '#2563EB' : '#94A3B8')
        .textAlign(TextAlign.Center)
        .padding({ left: 4, right: 4, top: 12, bottom: 12 })
        .backgroundColor(this.getCellState(day, slot) ? '#EFF6FF' : Color.Transparent)
        .border(this.getCellState(day, slot) ? { width: 1, color: '#BFDBFE' } : null)
        .borderRadius(4)
        .onClick(() => {
          this.handleToggle(day, slot);
        })
    }
    .layoutWeight(1)
    .padding(2)
  }

  build() {
    Column() {
      // 表头
      this.buildHeader()

      // 时间槽行
      ForEach(this.SLOT_ORDER, (slot: string) => {
        this.buildSlotRow(slot)
      }, (slot: string) => slot)
    }
    .width('100%')
    .borderRadius(12)
    .border({ width: 1, color: '#E2E8F0' })
    .backgroundColor(Color.White)
  }
}
