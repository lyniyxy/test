import React from 'react';

interface ImageDisplayProps {
  label: string;
  value?: string;
  className?: string;
}

const ImageDisplay: React.FC<ImageDisplayProps> = ({ label, value, className = '' }) => {
  // 从localStorage获取图片数据
  const getImageSrc = (imageKey: string) => {
    if (imageKey.startsWith('data:') || imageKey.startsWith('http')) {
      return imageKey; // 如果是完整的data URL或URL，直接使用
    }
    return localStorage.getItem(imageKey) || ''; // 从localStorage获取
  };

  const imageSrc = value ? getImageSrc(value) : '';

  return (
    <div className={className}>
      <label className="block text-xs font-medium text-slate-600 mb-2">{label}</label>
      <div className="w-full h-32 rounded-lg border border-slate-200 flex items-center justify-center bg-slate-50">
        {imageSrc ? (
          <img src={imageSrc} alt={label} className="w-full h-full object-cover rounded-lg" />
        ) : (
          <span className="text-xs text-slate-400">暂无图片</span>
        )}
      </div>
    </div>
  );
};

export default ImageDisplay;


