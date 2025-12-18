import React, { useMemo, useState } from 'react';
import Card from '../components/Card';
import ImageDisplay from '../components/ImageDisplay';
import { useAssets } from '../hooks/useAssets';

interface StudentAssetsProps {
  selectedStudentId?: string;
}

const StudentAssets: React.FC<StudentAssetsProps> = ({ selectedStudentId }) => {
  const { assets } = useAssets();
  const [selectedId, setSelectedId] = useState<string>(assets[0]?.id ?? '');

  const selectedAsset = useMemo(() => assets.find(a => a.id === selectedId), [assets, selectedId]);

  return (
    <div className="space-y-4">
      <div className="space-y-4">
        <Card title="资产列表" description="点击资产查看详细信息">
          <div className="overflow-hidden rounded-xl border border-slate-200">
            <div className="hidden bg-slate-50 px-3 py-2 text-xs font-semibold text-slate-600 sm:grid sm:grid-cols-3">
              <div>资产名称</div>
              <div>价格</div>
              <div>购入时间</div>
            </div>
            <div className="max-h-96 overflow-y-auto divide-y divide-slate-100">
              {assets.length === 0 ? (
                <div className="px-3 py-8 text-center text-sm text-slate-500">暂无资产数据</div>
              ) : (
                assets.map(asset => (
                  <button
                    key={asset.id}
                    onClick={() => setSelectedId(asset.id)}
                    className={`w-full px-3 py-3 text-left transition ${
                      asset.id === selectedId
                        ? 'bg-blue-50 text-blue-800'
                        : 'hover:bg-slate-50 text-slate-800'
                    }`}
                  >
                    <div className="flex flex-col gap-1 sm:hidden">
                      <span className="font-semibold">{asset.name}</span>
                      <div className="flex flex-wrap gap-2 text-xs text-slate-600">
                        <span>价格：{asset.price}</span>
                        <span>时间：{asset.purchasedAt}</span>
                      </div>
                    </div>
                    <div className="hidden grid-cols-3 items-center gap-2 sm:grid">
                      <span className="font-medium">{asset.name}</span>
                      <span className="text-sm text-blue-600">{asset.price}</span>
                      <span className="text-xs text-slate-600">{asset.purchasedAt}</span>
                    </div>
                  </button>
                ))
              )}
            </div>
          </div>
        </Card>

        {selectedAsset && (
          <Card title="资产详情" description={selectedAsset.name}>
            <div className="space-y-4">
              <div className="grid grid-cols-2 gap-3 text-sm">
                <div>
                  <span className="text-xs text-slate-500">型号</span>
                  <p className="mt-1 font-medium text-slate-900">
                    {selectedAsset.model || '未设置'}
                  </p>
                </div>
                <div>
                  <span className="text-xs text-slate-500">购入者</span>
                  <p className="mt-1 font-medium text-slate-900">
                    {selectedAsset.purchaser || '未设置'}
                  </p>
                </div>
                <div>
                  <span className="text-xs text-slate-500">价格</span>
                  <p className="mt-1 font-medium text-blue-600">{selectedAsset.price}</p>
                </div>
                <div>
                  <span className="text-xs text-slate-500">购入时间</span>
                  <p className="mt-1 font-medium text-slate-900">{selectedAsset.purchasedAt}</p>
                </div>
              </div>

              <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
                <ImageDisplay label="发票备份" value={selectedAsset.invoiceImage} />
                <ImageDisplay label="资产图片" value={selectedAsset.assetImage} />
              </div>
            </div>
          </Card>
        )}
      </div>
    </div>
  );
};

export default StudentAssets;

