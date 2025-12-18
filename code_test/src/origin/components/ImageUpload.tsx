import React, { useRef } from 'react';

interface ImageUploadProps {
  label: string;
  value?: string;
  onChange: (url: string) => void;
  className?: string;
}

const ImageUpload: React.FC<ImageUploadProps> = ({ label, value, onChange, className = '' }) => {
  const fileInputRef = useRef<HTMLInputElement>(null);

  // 从localStorage获取图片数据
  const getImageSrc = (imageKey: string) => {
    if (imageKey.startsWith('data:') || imageKey.startsWith('http')) {
      return imageKey; // 如果是完整的data URL或URL，直接使用
    }
    return localStorage.getItem(imageKey) || ''; // 从localStorage获取
  };

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      // 模拟图片上传，实际项目中应该上传到服务器
      const reader = new FileReader();
      reader.onloadend = () => {
        const imageData = reader.result as string;
        // 保存到localStorage以实现持久化
        const imageKey = `image_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
        localStorage.setItem(imageKey, imageData);

        // 存储图片键到当前资产
        onChange(imageKey);
      };
      reader.readAsDataURL(file);
    }
  };

  return (
    <div className={className}>
      <label className="block text-xs font-medium text-slate-600 mb-2">{label}</label>
      <div className="space-y-2">
        {value ? (
          <div className="relative">
            <img src={getImageSrc(value)} alt={label} className="w-full h-32 object-cover rounded-lg border border-slate-200" />
            <button
              type="button"
              onClick={() => onChange('')}
              className="absolute top-1 right-1 rounded-full bg-red-500 text-white p-1 text-xs hover:bg-red-600"
            >
              ✕
            </button>
          </div>
        ) : (
          <button
            type="button"
            onClick={() => fileInputRef.current?.click()}
            className="w-full h-32 border-2 border-dashed border-slate-300 rounded-lg flex flex-col items-center justify-center text-slate-500 hover:border-blue-400 hover:text-blue-600 transition"
          >
            <span className="text-2xl mb-1">📷</span>
            <span className="text-xs">点击上传图片</span>
          </button>
        )}
        <input
          ref={fileInputRef}
          type="file"
          accept="image/*"
          onChange={handleFileChange}
          className="hidden"
        />
      </div>
    </div>
  );
};

export default ImageUpload;


