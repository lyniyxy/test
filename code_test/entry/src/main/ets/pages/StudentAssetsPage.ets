import { AssetModel } from '../models/AssetModel';
import { AssetService } from '../services/AssetService';
import { CardComponent } from '../components/base/CardComponent';
import { ImageDisplay } from '../components/base/ImageComponent';

/**
 * 学生端 - 资产查看页面(只读)
 */
@Component
export struct StudentAssetsPage {
  @State private assets: AssetModel[] = [];
  @State private selectedAssetId: string = '';

  private assetService: AssetService = AssetService.getInstance();

  aboutToAppear(): void {
    this.loadData();
  }

  private loadData(): void {
    this.assets = this.assetService.getAssets();
    if (this.assets.length > 0 && !this.selectedAssetId) {
      this.selectedAssetId = this.assets[0].id;
    }
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
      // 资产列表
      CardComponent({
        title: '实验室资产列表',
        description: '点击资产查看详细信息',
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

      // 资产详情（只读）
      if (this.selectedAssetId && this.assetService.getAssetById(this.selectedAssetId)) {
        CardComponent({
          title: '资产详情',
          description: this.assetService.getAssetById(this.selectedAssetId)!.name,
          contentBuilder: () => {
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
                ImageDisplay({
                  label: '发票图片',
                  value: this.assetService.getAssetById(this.selectedAssetId)!.invoiceImage || ''
                })
                .layoutWeight(1)

                ImageDisplay({
                  label: '资产图片',
                  value: this.assetService.getAssetById(this.selectedAssetId)!.assetImage || ''
                })
                .layoutWeight(1)
              }
            }
          }
        })
      }

      // 提示信息
      Column({ space: 8 }) {
        Text('📌 说明:')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E293B')

        Text('• 此页面仅供查看实验室资产信息')
          .fontSize(12)
          .fontColor('#64748B')

        Text('• 如需借用或了解更多信息,请联系教师')
          .fontSize(12)
          .fontColor('#64748B')
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#F0FDF4')
      .borderRadius(12)
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8FAFC')
  }
}
