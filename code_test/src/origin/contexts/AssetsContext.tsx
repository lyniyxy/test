import React, { createContext, useContext, useState, ReactNode } from 'react';
import { assets as initialAssets, Asset } from '../data/mock';

interface AssetsContextType {
  assets: Asset[];
  addAsset: (asset: Omit<Asset, 'id'>) => Asset;
  deleteAsset: (id: string) => void;
  updateAsset: (id: string, updates: Partial<Asset>) => void;
}

const AssetsContext = createContext<AssetsContextType | undefined>(undefined);

export const AssetsProvider: React.FC<{ children: ReactNode }> = ({ children }) => {
  const [assets, setAssets] = useState<Asset[]>(initialAssets);

  const addAsset = (asset: Omit<Asset, 'id'>) => {
    const newAsset: Asset = {
      ...asset,
      id: `a${Date.now()}`
    };
    setAssets(prev => [...prev, newAsset]);
    return newAsset;
  };

  const deleteAsset = (id: string) => {
    setAssets(prev => prev.filter(a => a.id !== id));
  };

  const updateAsset = (id: string, updates: Partial<Asset>) => {
    setAssets(prev => prev.map(a => (a.id === id ? { ...a, ...updates } : a)));
  };

  return (
    <AssetsContext.Provider value={{ assets, addAsset, deleteAsset, updateAsset }}>
      {children}
    </AssetsContext.Provider>
  );
};

export const useAssets = () => {
  const context = useContext(AssetsContext);
  if (!context) {
    throw new Error('useAssets must be used within AssetsProvider');
  }
  return context;
};
