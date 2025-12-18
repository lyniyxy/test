/**
 * 日期时间工具类
 */
export class DateUtils {
  /**
   * 格式化日期时间为显示格式
   * @param dateTimeStr ISO格式的日期时间字符串
   * @returns 格式化后的字符串,如 "今日 15:00" 或 "12月10日 15:00"
   */
  static formatDateTime(dateTimeStr: string): string {
    if (!dateTimeStr) {
      return '';
    }
    
    const date = new Date(dateTimeStr);
    const now = new Date();
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    const targetDate = new Date(date.getFullYear(), date.getMonth(), date.getDate());
    
    const diffDays = Math.floor((targetDate.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));
    
    const hours = date.getHours().toString().padStart(2, '0');
    const minutes = date.getMinutes().toString().padStart(2, '0');
    const timeStr = `${hours}:${minutes}`;
    
    if (diffDays === 0) {
      return `今日 ${timeStr}`;
    } else if (diffDays === 1) {
      return `明日 ${timeStr}`;
    } else {
      const month = date.getMonth() + 1;
      const day = date.getDate();
      return `${month}月${day}日 ${timeStr}`;
    }
  }
  
  /**
   * 生成唯一ID
   * @returns 唯一标识符
   */
  static generateId(): string {
    return `${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  }
  
  /**
   * 格式化日期为 YYYY-MM-DD 格式
   * @param date Date对象
   * @returns YYYY-MM-DD格式的字符串
   */
  static formatDate(date: Date): string {
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }
}
