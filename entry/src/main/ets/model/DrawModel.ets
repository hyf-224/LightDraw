// 画布元素类型：矩形 / 圆形 / 文字
export type ElementType = 'rect' | 'circle' | 'text';

// 单个画布元素数据模型
export interface DrawElement {
  id: string;            // 元素唯一标识
  type: ElementType;     // 元素类型
  x: number;             // 相对画布左上角横坐标
  y: number;             // 相对画布左上角纵坐标
  width: number;         // 元素宽度
  height: number;        // 元素高度
  color: string;         // 填充 / 文字颜色
  content?: string;      // 文字元素内容
  fontSize?: number;     // 文字字号
  version: number;       // 版本号，属性变化时 +1，驱动列表重建
}

// 作品数据模型
export interface WorkItem {
  workId: string;        // 作品唯一标识
  name: string;          // 作品名称
  elementList: DrawElement[]; // 画布全部元素
  createTime: string;    // 创建/保存时间（字符串）
}

// 生成唯一 id（时间戳 + 随机数）
export function genId(): string {
  return `${Date.now()}_${Math.floor(Math.random() * 100000)}`;
}
