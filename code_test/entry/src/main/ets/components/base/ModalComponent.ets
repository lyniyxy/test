/**
 * 模态对话框组件
 */

// 默认空 Builder 函数
@Builder function EmptyBuilder() {}

@CustomDialog
export struct ModalComponent {
  controller?: CustomDialogController = undefined;
  title: string = '';
  showFooter: boolean = false; // 是否显示底部按钮区
  @BuilderParam contentBuilder: () => void = EmptyBuilder;
  @BuilderParam footerBuilder: () => void = EmptyBuilder;
  
  build() {
    Column({ space: 16 }) {
      // 标题栏
      Row() {
        Text(this.title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E293B')
          .layoutWeight(1)
        
        Button() {
          Text('✕')
            .fontSize(20)
            .fontColor('#64748B')
        }
        .width(32)
        .height(32)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.controller?.close();
        })
      }
      .width('100%')
      
      // 内容区
      Column() {
        this.contentBuilder()
      }
      .width('100%')
      
      // 底部按钮区(可选)
      if (this.showFooter) {
        Row() {
          this.footerBuilder()
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
      }
    }
    .width('100%')
    .padding(24)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }
}
