/**
 * 图片上传/显示组件
 * 支持图片预览和更换
 */

@Component
export struct ImageUpload {
  @Prop label: string = '';
  @Prop @Watch('onValueChange') value: string = '';
  @Prop onChange: ((url: string) => void) | null = null;
  @State private imageUrl: string = '';

  aboutToAppear(): void {
    this.imageUrl = this.value;
  }

  onValueChange(): void {
    this.imageUrl = this.value;
  }

  // 模拟选择图片
  private handleSelectImage(): void {
    // 实际应用中应该调用相机/相册API
    // 这里使用模拟URL
    const mockImageUrl = `https://picsum.photos/400/300?random=${Date.now()}`;
    this.imageUrl = mockImageUrl;
    if (this.onChange) {
      this.onChange(mockImageUrl);
    }
  }

  // 清除图片
  private handleClearImage(): void {
    this.imageUrl = '';
    if (this.onChange) {
      this.onChange('');
    }
  }

  build() {
    Column({ space: 8 }) {
      if (this.label) {
        Text(this.label)
          .fontSize(12)
          .fontColor('#64748B')
          .fontWeight(FontWeight.Medium)
      }

      if (this.imageUrl) {
        // 显示图片
        Column() {
          Image(this.imageUrl)
            .width('100%')
            .height(180)
            .objectFit(ImageFit.Cover)
            .borderRadius(8)

          Row({ space: 8 }) {
            Button('更换图片')
              .fontSize(12)
              .backgroundColor('#EFF6FF')
              .fontColor('#2563EB')
              .layoutWeight(1)
              .onClick(() => {
                this.handleSelectImage();
              })

            Button('删除')
              .fontSize(12)
              .backgroundColor('#FEF2F2')
              .fontColor('#DC2626')
              .layoutWeight(1)
              .onClick(() => {
                this.handleClearImage();
              })
          }
          .width('100%')
          .margin({ top: 8 })
        }
        .width('100%')
      } else {
        // 上传按钮
        Column() {
          Text('📷')
            .fontSize(32)
            .margin({ bottom: 8 })
          Text('点击上传图片')
            .fontSize(12)
            .fontColor('#64748B')
        }
        .width('100%')
        .height(180)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#F8FAFC')
        .borderRadius(8)
        .border({ width: 2, color: '#E2E8F0', style: BorderStyle.Dashed })
        .onClick(() => {
          this.handleSelectImage();
        })
      }
    }
    .width('100%')
  }
}

/**
 * 只读图片展示组件(学生端使用)
 */
@Component
export struct ImageDisplay {
  @Prop label: string = '';
  @Prop value: string = '';

  build() {
    Column({ space: 8 }) {
      if (this.label) {
        Text(this.label)
          .fontSize(12)
          .fontColor('#64748B')
          .fontWeight(FontWeight.Medium)
      }

      if (this.value) {
        Image(this.value)
          .width('100%')
          .height(180)
          .objectFit(ImageFit.Cover)
          .borderRadius(8)
          .border({ width: 1, color: '#E2E8F0' })
      } else {
        Column() {
          Text('暂无图片')
            .fontSize(12)
            .fontColor('#94A3B8')
        }
        .width('100%')
        .height(180)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#F8FAFC')
        .borderRadius(8)
        .border({ width: 1, color: '#E2E8F0' })
      }
    }
    .width('100%')
  }
}
