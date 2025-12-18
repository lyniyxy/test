import { useState, useEffect } from 'react';
import { assets as initialAssets, Asset } from '../data/mock';

// 全局资产状态，模拟全局数据同步
let globalAssets: Asset[] = [...initialAssets];
let assetListeners: Array<() => void> = [];

const notifyAssetListeners = () => {
  assetListeners.forEach(listener => listener());
};

export const useAssets = () => {
  const [assets, setAssets] = useState<Asset[]>(globalAssets);

  // 监听全局资产变化
  useEffect(() => {
    const listener = () => {
      setAssets([...globalAssets]);
    };
    assetListeners.push(listener);
    return () => {
      assetListeners = assetListeners.filter(l => l !== listener);
    };
  }, []);

  const addAsset = (asset: Omit<Asset, 'id'>) => {
    const newAsset: Asset = {
      ...asset,
      id: `a${Date.now()}`
    };
    globalAssets = [...globalAssets, newAsset];
    setAssets([...globalAssets]);
    notifyAssetListeners();
    return newAsset;
  };

  const deleteAsset = (id: string) => {
    globalAssets = globalAssets.filter(a => a.id !== id);
    setAssets([...globalAssets]);
    notifyAssetListeners();
  };

  const updateAsset = (id: string, updates: Partial<Asset>) => {
    globalAssets = globalAssets.map(a => (a.id === id ? { ...a, ...updates } : a));
    setAssets([...globalAssets]);
    notifyAssetListeners();
  };

  return {
    assets,
    addAsset,
    deleteAsset,
    updateAsset
  };
};

