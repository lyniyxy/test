/**
 * 资产数据模型
 */
export interface AssetModel {
  id: string;
  name: string;
  price: string;
  purchasedAt: string;
  model?: string;
  purchaser?: string;
  invoiceImage?: string;
  assetImage?: string;
}

// 资产创建参数接口
export interface CreateAssetParams {
  name: string;
  price: string;
  purchasedAt: string;
  model?: string;
  purchaser?: string;
}
