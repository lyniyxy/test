import React, { useMemo, useState } from 'react';
import Card from '../components/Card';
import Modal from '../components/Modal';
import ImageUpload from '../components/ImageUpload';
import { useAssets } from '../hooks/useAssets';

const Assets: React.FC = () => {
  const { assets, addAsset, deleteAsset, updateAsset } = useAssets();
  const [selectedId, setSelectedId] = useState<string>(assets[0]?.id ?? '');
  const [modal, setModal] = useState<'add' | 'delete' | 'edit' | null>(null);
  const [isEditing, setIsEditing] = useState(false);
  const [formData, setFormData] = useState({
    name: '',
    price: '',
    purchasedAt: '',
    model: '',
    purchaser: ''
  });
  const [editFormData, setEditFormData] = useState({
    name: '',
    price: '',
    purchasedAt: '',
    model: '',
    purchaser: ''
  });
  const [deleteTargetId, setDeleteTargetId] = useState<string>('');

  const selectedAsset = useMemo(() => assets.find(a => a.id === selectedId), [assets, selectedId]);

  const handleOpen = (type: 'add' | 'delete' | 'edit') => {
    setModal(type);
    if (type === 'add') {
      setFormData({ name: '', price: '', purchasedAt: '', model: '', purchaser: '' });
    } else if (type === 'delete') {
      setDeleteTargetId(selectedId);
    } else if (type === 'edit' && selectedAsset) {
      setEditFormData({
        name: selectedAsset.name,
        price: selectedAsset.price,
        purchasedAt: selectedAsset.purchasedAt,
        model: selectedAsset.model || '',
        purchaser: selectedAsset.purchaser || ''
      });
      setIsEditing(true);
    }
  };

  const handleClose = () => {
    setModal(null);
    setIsEditing(false);
    setFormData({ name: '', price: '', purchasedAt: '', model: '', purchaser: '' });
    setEditFormData({ name: '', price: '', purchasedAt: '', model: '', purchaser: '' });
    setDeleteTargetId('');
  };

  const handleAddAsset = () => {
    if (formData.name && formData.price && formData.purchasedAt) {
      const newAsset = addAsset({
        ...formData
      });
      setSelectedId(newAsset.id);
      handleClose();
    }
  };

  const handleDeleteAsset = () => {
    if (deleteTargetId) {
      deleteAsset(deleteTargetId);
      if (selectedId === deleteTargetId) {
        setSelectedId(assets.find(a => a.id !== deleteTargetId)?.id ?? assets[0]?.id ?? '');
      }
      handleClose();
    }
  };

  const handleSaveEdit = () => {
    if (selectedId && editFormData.name && editFormData.price && editFormData.purchasedAt) {
      updateAsset(selectedId, editFormData);
      setIsEditing(false);
      handleClose();
    }
  };

  const handleImageChange = (type: 'invoice' | 'asset', url: string) => {
    if (selectedId) {
      updateAsset(selectedId, {
        [type === 'invoice' ? 'invoiceImage' : 'assetImage']: url
      });
    }
  };

  return (
    <div className="space-y-4">
      <div className="space-y-4">
        <Card
          title="资产列表"
          description="点击资产查看详细信息"
          action={
            <div className="flex gap-2">
              <button
                className="rounded-xl border border-slate-200 px-3 py-2 text-sm font-medium text-slate-700 hover:border-blue-200 hover:text-blue-700"
                onClick={() => handleOpen('delete')}
                disabled={!selectedId}
              >
                删除资产
              </button>
              <button
                className="rounded-xl bg-blue-600 px-3 py-2 text-sm font-medium text-white shadow hover:bg-blue-700"
                onClick={() => handleOpen('add')}
              >
                添加资产
              </button>
            </div>
          }
        >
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
          <Card
            title="资产详情"
            description={selectedAsset.name}
            action={
              <button
                className="rounded-xl border border-blue-200 bg-blue-50 px-3 py-2 text-xs font-semibold text-blue-700 hover:bg-blue-100"
                onClick={() => handleOpen('edit')}
              >
                编辑
              </button>
            }
          >
            {isEditing ? (
              <div className="space-y-4">
                <div className="grid grid-cols-2 gap-3 text-sm">
                  <label className="block">
                    <span className="text-xs text-slate-500">资产名称 *</span>
                    <input
                      type="text"
                      value={editFormData.name}
                      onChange={(e) => setEditFormData({ ...editFormData, name: e.target.value })}
                      className="mt-1 w-full rounded-lg border border-slate-200 px-2 py-1 text-sm focus:border-blue-400 focus:outline-none"
                    />
                  </label>
                  <label className="block">
                    <span className="text-xs text-slate-500">价格 *</span>
                    <input
                      type="text"
                      value={editFormData.price}
                      onChange={(e) => setEditFormData({ ...editFormData, price: e.target.value })}
                      className="mt-1 w-full rounded-lg border border-slate-200 px-2 py-1 text-sm focus:border-blue-400 focus:outline-none"
                    />
                  </label>
                  <label className="block">
                    <span className="text-xs text-slate-500">购入时间 *</span>
                    <input
                      type="date"
                      value={editFormData.purchasedAt}
                      onChange={(e) => setEditFormData({ ...editFormData, purchasedAt: e.target.value })}
                      className="mt-1 w-full rounded-lg border border-slate-200 px-2 py-1 text-sm focus:border-blue-400 focus:outline-none"
                    />
                  </label>
                  <label className="block">
                    <span className="text-xs text-slate-500">型号</span>
                    <input
                      type="text"
                      value={editFormData.model}
                      onChange={(e) => setEditFormData({ ...editFormData, model: e.target.value })}
                      className="mt-1 w-full rounded-lg border border-slate-200 px-2 py-1 text-sm focus:border-blue-400 focus:outline-none"
                    />
                  </label>
                  <label className="block">
                    <span className="text-xs text-slate-500">购入者</span>
                    <input
                      type="text"
                      value={editFormData.purchaser}
                      onChange={(e) => setEditFormData({ ...editFormData, purchaser: e.target.value })}
                      className="mt-1 w-full rounded-lg border border-slate-200 px-2 py-1 text-sm focus:border-blue-400 focus:outline-none"
                    />
                  </label>
                </div>
                <div className="flex justify-end gap-2">
                  <button
                    className="rounded-lg border border-slate-200 px-3 py-1.5 text-xs"
                    onClick={() => {
                      setIsEditing(false);
                      handleClose();
                    }}
                  >
                    取消
                  </button>
                  <button
                    className="rounded-lg bg-blue-600 px-3 py-1.5 text-xs text-white hover:bg-blue-700 disabled:opacity-50"
                    onClick={handleSaveEdit}
                    disabled={!editFormData.name || !editFormData.price || !editFormData.purchasedAt}
                  >
                    保存
                  </button>
                </div>
              </div>
            ) : (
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
                  <ImageUpload
                    label="发票备份"
                    value={selectedAsset.invoiceImage}
                    onChange={(url) => handleImageChange('invoice', url)}
                  />
                  <ImageUpload
                    label="资产图片"
                    value={selectedAsset.assetImage}
                    onChange={(url) => handleImageChange('asset', url)}
                  />
                </div>
              </div>
            )}
          </Card>
        )}
      </div>

      <Modal open={modal === 'add'} title="添加资产" onClose={handleClose}>
        <div className="space-y-3">
          <label className="block">
            <span className="text-xs font-medium text-slate-600">资产名称 *</span>
            <input
              type="text"
              value={formData.name}
              onChange={(e) => setFormData({ ...formData, name: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：新显微镜"
            />
          </label>
          <label className="block">
            <span className="text-xs font-medium text-slate-600">价格 *</span>
            <input
              type="text"
              value={formData.price}
              onChange={(e) => setFormData({ ...formData, price: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：¥12,000"
            />
          </label>
          <label className="block">
            <span className="text-xs font-medium text-slate-600">购入时间 *</span>
            <input
              type="date"
              value={formData.purchasedAt}
              onChange={(e) => setFormData({ ...formData, purchasedAt: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
            />
          </label>
          <label className="block">
            <span className="text-xs font-medium text-slate-600">型号</span>
            <input
              type="text"
              value={formData.model}
              onChange={(e) => setFormData({ ...formData, model: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：Creality Ender-3 V2"
            />
          </label>
          <label className="block">
            <span className="text-xs font-medium text-slate-600">购入者</span>
            <input
              type="text"
              value={formData.purchaser}
              onChange={(e) => setFormData({ ...formData, purchaser: e.target.value })}
              className="mt-1 w-full rounded-xl border border-slate-200 px-3 py-2 text-sm focus:border-blue-400 focus:outline-none"
              placeholder="例如：Dr. Lee"
            />
          </label>
        </div>
        <div className="flex justify-end gap-2 pt-4">
          <button className="rounded-xl border border-slate-200 px-4 py-2 text-sm" onClick={handleClose}>
            取消
          </button>
          <button
            className="rounded-xl bg-blue-600 px-4 py-2 text-sm text-white hover:bg-blue-700 disabled:opacity-50"
            onClick={handleAddAsset}
            disabled={!formData.name || !formData.price || !formData.purchasedAt}
          >
            保存
          </button>
        </div>
      </Modal>

      <Modal open={modal === 'delete'} title="删除资产" onClose={handleClose}>
        <div className="space-y-3">
          <p className="text-sm text-slate-700">
            确认删除资产 <span className="font-semibold text-slate-900">{selectedAsset?.name}</span>？
          </p>
          <p className="text-xs text-slate-500">此操作无法撤销，请谨慎操作。</p>
        </div>
        <div className="flex justify-end gap-2 pt-4">
          <button className="rounded-xl border border-slate-200 px-4 py-2 text-sm" onClick={handleClose}>
            取消
          </button>
          <button
            className="rounded-xl bg-red-500 px-4 py-2 text-sm text-white hover:bg-red-600"
            onClick={handleDeleteAsset}
          >
            确认删除
          </button>
        </div>
      </Modal>
    </div>
  );
};

export default Assets;
