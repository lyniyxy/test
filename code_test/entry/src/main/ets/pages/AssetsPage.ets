import { AssetModel } from '../models/AssetModel';
import { AssetService } from '../services/AssetService';
import { CardComponent } from '../components/base/CardComponent';
import { ModalComponent } from '../components/base/ModalComponent';
import { ImageUpload } from '../components/base/ImageComponent';

/**
 * 资产管理页面（教师端） - 完全对齐 origin/Assets.tsx
 */
@Component
export struct AssetsPage {
  @State private assets: AssetModel[] = [];
  @State private selectedAssetId: string = '';
  @State private isEditing: boolean = false;

  // 表单数据
  @State private formName: string = '';
  @State private formPrice: string = '';
  @State private formPurchasedAt: string = '';
  @State private formModel: string = '';
  @State private formPurchaser: string = '';

  @State private editName: string = '';
  @State private editPrice: string = '';
  @State private editPurchasedAt: string = '';
  @State private editModel: string = '';
  @State private editPurchaser: string = '';

  @State private deleteTargetId: string = '';

  private assetService: AssetService = AssetService.getInstance();

  // Modal 控制器
  private addAssetDialogController?: CustomDialogController;
  private deleteAssetDialogController?: CustomDialogController;

  aboutToAppear(): void {
    this.loadData();
  }

  private loadData(): void {
    this.assets = this.assetService.getAssets();
    if (this.assets.length > 0 && !this.selectedAssetId) {
      this.selectedAssetId = this.assets[0].id;
    }
  }

  private handleAddAsset(): void {
    if (this.formName && this.formPrice && this.formPurchasedAt) {
      const newAsset = this.assetService.addAsset({
        name: this.formName,
        price: this.formPrice,
        purchasedAt: this.formPurchasedAt,
        model: this.formModel,
        purchaser: this.formPurchaser
      });
      this.selectedAssetId = newAsset.id;
      this.loadData();
      this.closeAddAssetModal();
    }
  }

  private handleDeleteAsset(): void {
    if (this.deleteTargetId) {
      this.assetService.deleteAsset(this.deleteTargetId);
      if (this.selectedAssetId === this.deleteTargetId) {
        const remaining = this.assetService.getAssets();
        this.selectedAssetId = remaining.length > 0 ? remaining[0].id : '';
      }
      this.loadData();
      this.closeDeleteAssetModal();
    }
  }

  private handleSaveEdit(): void {
    if (this.selectedAssetId && this.editName && this.editPrice && this.editPurchasedAt) {
      this.assetService.updateAsset(this.selectedAssetId, {
        name: this.editName,
        price: this.editPrice,
        purchasedAt: this.editPurchasedAt,
        model: this.editModel,
        purchaser: this.editPurchaser
      });
      this.isEditing = false;
      this.loadData();
    }
  }

  private handleImageChange(type: 'invoice' | 'asset', url: string): void {
    if (this.selectedAssetId) {
      if (type === 'invoice') {
        this.assetService.updateAsset(this.selectedAssetId, {
          invoiceImage: url
        });
      } else {
        this.assetService.updateAsset(this.selectedAssetId, {
          assetImage: url
        });
      }
      this.loadData();
    }
  }

  private openEditMode(): void {
    const asset = this.assetService.getAssetById(this.selectedAssetId);
    if (asset) {
      this.editName = asset.name;
      this.editPrice = asset.price;
      this.editPurchasedAt = asset.purchasedAt;
      this.editModel = asset.model || '';
      this.editPurchaser = asset.purchaser || '';
      this.isEditing = true;
    }
  }

  private openAddAssetModal(): void {
    this.addAssetDialogController = new CustomDialogController({
      builder: ModalComponent({
        title: '添加资产',
        showFooter: true,
        contentBuilder: () => {
          this.buildAddAssetForm()
        },
        footerBuilder: () => {
          this.buildAddAssetFooter()
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center,
      customStyle: true
    });
    this.addAssetDialogController.open();
  }

  private closeAddAssetModal(): void {
    this.formName = '';
    this.formPrice = '';
    this.formPurchasedAt = '';
    this.formModel = '';
    this.formPurchaser = '';
    if (this.addAssetDialogController) {
      this.addAssetDialogController.close();
    }
  }

  private openDeleteAssetModal(): void {
    this.deleteTargetId = this.selectedAssetId;
    this.deleteAssetDialogController = new CustomDialogController({
      builder: ModalComponent({
        title: '删除资产',
        showFooter: true,
        contentBuilder: () => {
          this.buildDeleteAssetForm()
        },
        footerBuilder: () => {
          this.buildDeleteAssetFooter()
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center,
      customStyle: true
    });
    this.deleteAssetDialogController.open();
  }

  private closeDeleteAssetModal(): void {
    this.deleteTargetId = '';
    if (this.deleteAssetDialogController) {
      this.deleteAssetDialogController.close();
    }
  }

  @Builder
  private buildAddAssetForm() {
    Column({ space: 12 }) {
      Column({ space: 4 }) {
        Text('资产名称 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：新显微镜' })
          .onChange((value: string) => {
            this.formName = value;
          })
      }

      Column({ space: 4 }) {
        Text('价格 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：¥12,000' })
          .onChange((value: string) => {
            this.formPrice = value;
          })
      }

      Column({ space: 4 }) {
        Text('购入时间 *')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: 'YYYY-MM-DD' })
          .onChange((value: string) => {
            this.formPurchasedAt = value;
          })
      }

      Column({ space: 4 }) {
        Text('型号')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：Creality Ender-3 V2' })
          .onChange((value: string) => {
            this.formModel = value;
          })
      }

      Column({ space: 4 }) {
        Text('购入者')
          .fontSize(12)
          .fontColor('#64748B')
        TextInput({ placeholder: '例如：Dr. Lee' })
          .onChange((value: string) => {
            this.formPurchaser = value;
          })
      }
    }
    .width('100%')
  }

  @Builder
  private buildAddAssetFooter() {
    Row({ space: 8 }) {
      Button('取消')
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .fontColor('#64748B')
        .borderWidth(1)
        .borderColor('#E2E8F0')
        .onClick(() => {
          this.closeAddAssetModal();
        })

      Button('保存')
        .fontSize(14)
        .backgroundColor('#2563EB')
        .fontColor(Color.White)
        .enabled(!!this.formName && !!this.formPrice && !!this.formPurchasedAt)
        .onClick(() => {
          this.handleAddAsset();
        })
    }
  }

  @Builder
  private buildDeleteAssetForm() {
    Column({ space: 12 }) {
      if (this.deleteTargetId && this.assetService.getAssetById(this.deleteTargetId)) {
        Text(`确认删除资产 "${this.assetService.getAssetById(this.deleteTargetId)?.name}"？`)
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
  private buildDeleteAssetFooter() {
    Row({ space: 8 }) {
      Button('取消')
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .fontColor('#64748B')
        .borderWidth(1)
        .borderColor('#E2E8F0')
        .onClick(() => {
          this.closeDeleteAssetModal();
        })

      Button('确认删除')
        .fontSize(14)
        .backgroundColor('#DC2626')
        .fontColor(Color.White)
        .onClick(() => {
          this.handleDeleteAsset();
        })
    }
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
      // 资产列表
      CardComponent({
        title: '资产列表',
        description: '点击资产查看详细信息',
        actionBuilder: () => {
          Row({ space: 8 }) {
            Button('删除资产')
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
              .enabled(!!this.selectedAssetId)
              .onClick(() => {
                this.openDeleteAssetModal();
              })

            Button('添加资产')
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
                this.openAddAssetModal();
              })
          }
        },
        contentBuilder: () => {
          Column() {
            Scroll() {
              Column() {
                if (this.assets.length === 0) {
                  Text('暂无资产数据')
                    .fontSize(14)
                    .fontColor('#64748B')
                    .width('100%')
                    .textAlign(TextAlign.Center)
                    .padding(32)
                } else {
                  ForEach(this.assets, (asset: AssetModel) => {
                    Row() {
                      Column({ space: 4 }) {
                        Text(asset.name)
                          .fontSize(14)
                          .fontWeight(FontWeight.Bold)
                          .fontColor('#1E293B')
                        Row({ space: 8 }) {
                          Text(`价格：${asset.price}`)
                            .fontSize(12)
                            .fontColor('#2563EB')
                          Text(`时间：${asset.purchasedAt}`)
                            .fontSize(12)
                            .fontColor('#64748B')
                        }
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                    }
                    .width('100%')
                    .padding(12)
                    .backgroundColor(asset.id === this.selectedAssetId ? '#EFF6FF' : Color.White)
                    .onClick(() => {
                      this.selectedAssetId = asset.id;
                      this.isEditing = false;
                    })
                  }, (asset: AssetModel) => asset.id)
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

      // 资产详情
      if (this.selectedAssetId && this.assetService.getAssetById(this.selectedAssetId)) {
        CardComponent({
            title: '资产详情',
            description: this.assetService.getAssetById(this.selectedAssetId)!.name,
            actionBuilder: () => {
              Row() {
                Button('编辑')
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
                    this.openEditMode();
                  })
              }
            },
            contentBuilder: () => {
              Column({ space: 16 }) {
                if (this.isEditing) {
                  // 编辑模式
                  Column({ space: 12 }) {
                    Row({ space: 12 }) {
                      Column({ space: 4 }) {
                        Text('资产名称 *')
                          .fontSize(12)
                          .fontColor('#64748B')
                        TextInput({ text: this.editName })
                          .fontSize(14)
                          .onChange((value: string) => {
                            this.editName = value;
                          })
                      }
                      .layoutWeight(1)

                      Column({ space: 4 }) {
                        Text('价格 *')
                          .fontSize(12)
                          .fontColor('#64748B')
                        TextInput({ text: this.editPrice })
                          .fontSize(14)
                          .onChange((value: string) => {
                            this.editPrice = value;
                          })
                      }
                      .layoutWeight(1)
                    }

                    Row({ space: 12 }) {
                      Column({ space: 4 }) {
                        Text('购入时间 *')
                          .fontSize(12)
                          .fontColor('#64748B')
                        TextInput({ text: this.editPurchasedAt })
                          .fontSize(14)
                          .onChange((value: string) => {
                            this.editPurchasedAt = value;
                          })
                      }
                      .layoutWeight(1)

                      Column({ space: 4 }) {
                        Text('型号')
                          .fontSize(12)
                          .fontColor('#64748B')
                        TextInput({ text: this.editModel })
                          .fontSize(14)
                          .onChange((value: string) => {
                            this.editModel = value;
                          })
                      }
                      .layoutWeight(1)
                    }

                    Column({ space: 4 }) {
                      Text('购入者')
                        .fontSize(12)
                        .fontColor('#64748B')
                      TextInput({ text: this.editPurchaser })
                        .fontSize(14)
                        .onChange((value: string) => {
                          this.editPurchaser = value;
                        })
                    }

                    Row({ space: 8 }) {
                      Button('取消')
                        .fontSize(12)
                        .borderWidth(1)
                        .borderColor('#E2E8F0')
                        .backgroundColor(Color.Transparent)
                        .fontColor('#64748B')
                        .padding({
                          left: 12,
                          right: 12,
                          top: 6,
                          bottom: 6
                        })
                        .onClick(() => {
                          this.isEditing = false;
                        })

                      Button('保存')
                        .fontSize(12)
                        .backgroundColor('#2563EB')
                        .fontColor(Color.White)
                        .padding({
                          left: 12,
                          right: 12,
                          top: 6,
                          bottom: 6
                        })
                        .enabled(!!this.editName && !!this.editPrice && !!this.editPurchasedAt)
                        .onClick(() => {
                          this.handleSaveEdit();
                        })
                    }
                    .justifyContent(FlexAlign.End)
                  }
                } else {
                  // 查看模式
                  Column({ space: 16 }) {
                    Row({ space: 12 }) {
                      Column({ space: 4 }) {
                        Text('型号')
                          .fontSize(12)
                          .fontColor('#64748B')
                        Text(this.assetService.getAssetById(this.selectedAssetId)!.model || '未设置')
                          .fontSize(14)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#1E293B')
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)

                      Column({ space: 4 }) {
                        Text('购入者')
                          .fontSize(12)
                          .fontColor('#64748B')
                        Text(this.assetService.getAssetById(this.selectedAssetId)!.purchaser || '未设置')
                          .fontSize(14)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#1E293B')
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                    }

                    Row({ space: 12 }) {
                      Column({ space: 4 }) {
                        Text('价格')
                          .fontSize(12)
                          .fontColor('#64748B')
                        Text(this.assetService.getAssetById(this.selectedAssetId)!.price)
                          .fontSize(14)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#2563EB')
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)

                      Column({ space: 4 }) {
                        Text('购入时间')
                          .fontSize(12)
                          .fontColor('#64748B')
                        Text(this.assetService.getAssetById(this.selectedAssetId)!.purchasedAt)
                          .fontSize(14)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#1E293B')
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                    }

                    Row({ space: 16 }) {
                      ImageUpload({
                        label: '发票备份',
                        value: this.assetService.getAssetById(this.selectedAssetId)!.invoiceImage || '',
                        onChange: (url: string) => {
                          this.handleImageChange('invoice', url);
                        }
                      })
                      .layoutWeight(1)

                      ImageUpload({
                        label: '资产图片',
                        value: this.assetService.getAssetById(this.selectedAssetId)!.assetImage || '',
                        onChange: (url: string) => {
                          this.handleImageChange('asset', url);
                        }
                      })
                      .layoutWeight(1)
                    }
                  }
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
