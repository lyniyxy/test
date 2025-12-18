/**
 * 卡片组件 - 用于包裹内容区域
 */

// 默认空 Builder 函数
@Builder function EmptyBuilder() {}

@Component
export struct CardComponent {
  title?: string = '';
  description?: string = '';
  @BuilderParam actionBuilder: () => void = EmptyBuilder;
  @BuilderParam contentBuilder: () => void = EmptyBuilder;
  
  @Builder
  private buildHeader() {
    Row() {
      Column({ space: 4 }) {
        if (this.title) {
          Text(this.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1E293B')
        }
        if (this.description) {
          Text(this.description)
            .fontSize(14)
            .fontColor('#64748B')
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      
      this.actionBuilder()
    }
    .width('100%')
    .margin({ bottom: 12 })
    .alignItems(VerticalAlign.Top)
  }
  
  build() {
    Column() {
      this.buildHeader()
      this.contentBuilder()
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .shadow({
      radius: 2,
      color: 'rgba(0, 0, 0, 0.05)',
      offsetY: 1
    })
    .border({
      width: 1,
      color: '#E2E8F0'
    })
  }
}
