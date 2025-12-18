import { AssetModel, CreateAssetParams } from '../models/AssetModel';
import { MockData } from './data/MockData';
import { DateUtils } from '../common/utils/DateUtils';

/**
 * 资产更新参数接口
 */
export interface UpdateAssetParams {
  name?: string;
  price?: string;
  purchasedAt?: string;
  model?: string;
  purchaser?: string;
  invoiceImage?: string;
  assetImage?: string;
}

/**
 * 资产管理服务(单例模式)
 */
export class AssetService {
  private static instance: AssetService;
  private assets: AssetModel[] = [];
  
  private constructor() {
    this.assets = MockData.INITIAL_ASSETS.slice();
  }
  
  public static getInstance(): AssetService {
    if (!AssetService.instance) {
      AssetService.instance = new AssetService();
    }
    return AssetService.instance;
  }
  
  public getAssets(): AssetModel[] {
    return this.assets.slice();
  }
  
  public getAssetById(id: string): AssetModel | undefined {
    return this.assets.find(a => a.id === id);
  }
  
  public addAsset(assetData: CreateAssetParams): AssetModel {
    const newAsset: AssetModel = {
      id: DateUtils.generateId(),
      name: assetData.name,
      price: assetData.price,
      purchasedAt: assetData.purchasedAt,
      model: assetData.model,
      purchaser: assetData.purchaser,
      invoiceImage: '',
      assetImage: ''
    };
    this.assets.push(newAsset);
    return newAsset;
  }
  
  public updateAsset(id: string, updates: UpdateAssetParams): boolean {
    const asset = this.assets.find(a => a.id === id);
    if (!asset) {
      return false;
    }
    
    // 逐属性赋值(符合ArkTS规范)
    if (updates.name !== undefined) asset.name = updates.name;
    if (updates.price !== undefined) asset.price = updates.price;
    if (updates.purchasedAt !== undefined) asset.purchasedAt = updates.purchasedAt;
    if (updates.model !== undefined) asset.model = updates.model;
    if (updates.purchaser !== undefined) asset.purchaser = updates.purchaser;
    if (updates.invoiceImage !== undefined) asset.invoiceImage = updates.invoiceImage;
    if (updates.assetImage !== undefined) asset.assetImage = updates.assetImage;
    
    return true;
  }
  
  public deleteAsset(id: string): boolean {
    const index = this.assets.findIndex(a => a.id === id);
    if (index === -1) {
      return false;
    }
    this.assets.splice(index, 1);
    return true;
  }
}
