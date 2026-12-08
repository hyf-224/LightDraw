import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { DrawElement, ElementType, WorkItem, genId } from '../model/DrawModel';
import { saveWork, getWorkById } from '../utils/StorageUtil';

@Entry
@Component
struct EditPage {
  @State workId: string = '';
  @State workName: string = '';
  @State elements: DrawElement[] = [];
  @State selectedId: string = '';
  @State currentColor: string = '#3366FF';
  @State newSize: number = 100;
  @State textContent: string = '文本';
  @State eraserMode: boolean = false;      // 橡皮擦模式
  @State undoStack: DrawElement[][] = [];   // 撤销历史快照栈

  private context: common.Context = getContext(this) as common.Context;
  private colorList: string[] = ['#3366FF', '#FF4D4F', '#52C41A', '#FAAD14', '#722ED1', '#13C2C2', '#000000'];
  private static MAX_HISTORY: number = 50;

  // 拖动临时记录
  private touchStartX: number = 0;
  private touchStartY: number = 0;
  private touchBaseX: number = 0;
  private touchBaseY: number = 0;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    this.workId = params && params.workId ? params.workId : '';

    if (this.workId) {
      const work = getWorkById(this.context, this.workId);
      if (work) {
        this.workName = work.name;
        this.elements = work.elementList.map((e: DrawElement): DrawElement => {
          return {
            id: e.id, type: e.type, x: e.x, y: e.y,
            width: e.width, height: e.height, color: e.color,
            content: e.content, fontSize: e.fontSize,
            version: e.version ?? 1
          };
        });
        return;
      }
    }
    this.workName = `未命名作品 ${new Date().toLocaleString()}`;
  }

  // 深拷贝当前画布作为历史快照，压入撤销栈
  private pushHistory(): void {
    const snapshot: DrawElement[] = JSON.parse(JSON.stringify(this.elements)) as DrawElement[];
    this.undoStack = this.undoStack.concat([snapshot]);
    if (this.undoStack.length > EditPage.MAX_HISTORY) {
      this.undoStack = this.undoStack.slice(1);
    }
  }

  // 撤销：恢复上一步快照
  private undo(): void {
    if (this.undoStack.length === 0) {
      return;
    }
    const last: DrawElement[] = this.undoStack[this.undoStack.length - 1];
    this.undoStack = this.undoStack.slice(0, this.undoStack.length - 1);
    this.elements = JSON.parse(JSON.stringify(last)) as DrawElement[];
    this.selectedId = '';
    this.eraserMode = false;
  }

  // 添加元素
  private addElement(type: ElementType): void {
    this.pushHistory();
    const element: DrawElement = {
      id: genId(),
      type: type,
      x: 40 + Math.floor(Math.random() * 80),
      y: 40 + Math.floor(Math.random() * 80),
      width: this.newSize,
      height: type === 'text' ? 40 : this.newSize,
      color: this.currentColor,
      content: type === 'text' ? this.textContent : undefined,
      fontSize: 18,
      version: 1
    };
    this.elements = this.elements.concat([element]);
    this.selectedId = element.id;
  }

  // 选中元素（橡皮擦模式下则擦除该元素）
  private selectElement(id: string): void {
    if (this.eraserMode) {
      this.eraseElement(id);
      return;
    }
    this.selectedId = id;
    const target: DrawElement | undefined =
      this.elements.find((e: DrawElement): boolean => e.id === id);
    if (target && target.type === 'text') {
      this.textContent = target.content ?? '文本';
    }
  }

  // 拖动元素，更新坐标
  private moveElement(id: string, x: number, y: number): void {
    if (this.eraserMode) {
      return;
    }
    const nx: number = Math.max(0, x);
    const ny: number = Math.max(0, y);
    this.elements = this.elements.map((e: DrawElement): DrawElement => {
      if (e.id !== id) {
        return e;
      }
      const c: DrawElement = {
        id: e.id, type: e.type, x: nx, y: ny,
        width: e.width, height: e.height, color: e.color,
        content: e.content, fontSize: e.fontSize,
        version: e.version + 1
      };
      return c;
    });
  }

  // 给选中元素上色
  private applyColor(color: string): void {
    this.currentColor = color;
    if (!this.selectedId) {
      return;
    }
    this.pushHistory();
    this.elements = this.elements.map((e: DrawElement): DrawElement => {
      if (e.id !== this.selectedId) {
        return e;
      }
      const c: DrawElement = {
        id: e.id, type: e.type, x: e.x, y: e.y,
        width: e.width, height: e.height, color: color,
        content: e.content, fontSize: e.fontSize,
        version: e.version + 1
      };
      return c;
    });
  }

  // 调整选中元素尺寸
  private resizeSelected(delta: number): void {
    if (!this.selectedId) {
      return;
    }
    this.pushHistory();
    this.elements = this.elements.map((e: DrawElement): DrawElement => {
      if (e.id !== this.selectedId) {
        return e;
      }
      const w: number = Math.max(30, e.width + delta);
      const h: number = e.type === 'text' ? e.height : Math.max(30, e.height + delta);
      const c: DrawElement = {
        id: e.id, type: e.type, x: e.x, y: e.y,
        width: w, height: h, color: e.color,
        content: e.content, fontSize: e.fontSize,
        version: e.version + 1
      };
      return c;
    });
  }

  // 修改选中文字内容
  private changeText(content: string): void {
    this.textContent = content;
    if (!this.selectedId) {
      return;
    }
    this.pushHistory();
    this.elements = this.elements.map((e: DrawElement): DrawElement => {
      if (e.id !== this.selectedId) {
        return e;
      }
      const c: DrawElement = {
        id: e.id, type: e.type, x: e.x, y: e.y,
        width: e.width, height: e.height, color: e.color,
        content: content, fontSize: e.fontSize,
        version: e.version + 1
      };
      return c;
    });
  }

  // 擦除（删除）指定元素
  private eraseElement(id: string): void {
    this.pushHistory();
    this.elements = this.elements.filter((e: DrawElement): boolean => e.id !== id);
    if (this.selectedId === id) {
      this.selectedId = '';
    }
  }

  // 删除选中元素
  private deleteSelected(): void {
    if (!this.selectedId) {
      return;
    }
    this.pushHistory();
    this.elements = this.elements.filter((e: DrawElement): boolean => e.id !== this.selectedId);
    this.selectedId = '';
  }

  // 切换橡皮擦模式
  private toggleEraser(): void {
    this.eraserMode = !this.eraserMode;
    if (this.eraserMode) {
      this.selectedId = '';
    }
  }

  // 保存作品并返回首页
  private save(): void {
    const work: WorkItem = {
      workId: this.workId || genId(),
      name: this.workName || '未命名作品',
      elementList: this.elements,
      createTime: new Date().toLocaleString()
    };
    saveWork(this.context, work);
    router.back();
  }

  build() {
    Column() {
      // 顶部栏
      Row() {
        Button('返回')
          .backgroundColor('#EEEEEE')
          .fontColor('#333333')
          .onClick((): void => { router.back(); })
        TextInput({ text: this.workName })
          .layoutWeight(1)
          .margin({ left: 12, right: 12 })
          .onChange((value: string): void => { this.workName = value; })
        Button('保存')
          .backgroundColor('#3366FF')
          .onClick((): void => { this.save(); })
      }
      .width('100%')
      .padding(12)

      // 工具栏第一行：添加元素 + 撤销/橡皮擦
      Row({ space: 8 }) {
        Button('矩形').onClick((): void => { this.addElement('rect'); })
        Button('圆形').onClick((): void => { this.addElement('circle'); })
        Button('文字').onClick((): void => { this.addElement('text'); })
        Blank()
        Button('撤销')
          .backgroundColor(this.undoStack.length > 0 ? '#FFA940' : '#D9D9D9')
          .onClick((): void => { this.undo(); })
        Button('橡皮擦')
          .backgroundColor(this.eraserMode ? '#FF4D4F' : '#EEEEEE')
          .fontColor(this.eraserMode ? Color.White : '#333333')
          .onClick((): void => { this.toggleEraser(); })
      }
      .width('100%')
      .padding({ left: 12, right: 12, bottom: 8 })

      // 工具栏第二行：尺寸 + 删除
      Row({ space: 8 }) {
        Button('缩小').onClick((): void => { this.resizeSelected(-20); })
        Button('放大').onClick((): void => { this.resizeSelected(20); })
        Blank()
        Button('删除').backgroundColor('#FF4D4F').onClick((): void => { this.deleteSelected(); })
      }
      .width('100%')
      .padding({ left: 12, right: 12, bottom: 8 })

      // 颜色选择
      Row({ space: 10 }) {
        Text('颜色').fontSize(14)
        ForEach(this.colorList, (color: string): void => {
          Circle({ width: 28, height: 28 })
            .fill(color)
            .border(this.currentColor === color ? { width: 2, color: '#333333' } :
              { width: 0, color: Color.Transparent })
            .onClick((): void => { this.applyColor(color); })
        })
      }
      .width('100%')
      .padding({ left: 12, right: 12, bottom: 8 })

      // 文字内容编辑（选中文字时生效）
      Row({ space: 10 }) {
        Text('文字内容').fontSize(14)
        TextInput({ text: this.textContent })
          .layoutWeight(1)
          .onChange((value: string): void => { this.changeText(value); })
      }
      .width('100%')
      .padding({ left: 12, right: 12, bottom: 8 })

      // 画布区域（元素直接内联渲染，数据绑定页面 @State）
      Stack() {
        ForEach(this.elements, (item: DrawElement): void => {
          Stack() {
            if (item.type === 'rect') {
              Rect({ width: item.width, height: item.height })
                .fill(item.color)
            } else if (item.type === 'circle') {
              Circle({ width: item.width, height: item.height })
                .fill(item.color)
            } else {
              Text(item.content ?? '文本')
                .fontSize(item.fontSize ?? 18)
                .fontColor(item.color)
                .maxLines(1)
            }
          }
          .position({ x: item.x, y: item.y })
          .width(item.width)
          .height(item.height)
          .border(item.id === this.selectedId ?
            { width: 2, color: '#FF3366', style: BorderStyle.Dashed } :
            { width: 0, color: Color.Transparent })
          .onTouch((event: TouchEvent): void => {
            if (event.type === TouchType.Down) {
              this.touchStartX = event.touches[0].x;
              this.touchStartY = event.touches[0].y;
              this.touchBaseX = item.x;
              this.touchBaseY = item.y;
              this.selectElement(item.id);
            } else if (event.type === TouchType.Move) {
              const dx: number = event.touches[0].x - this.touchStartX;
              const dy: number = event.touches[0].y - this.touchStartY;
              this.moveElement(item.id, this.touchBaseX + dx, this.touchBaseY + dy);
            }
          })
        }, (item: DrawElement): string => `${item.id}_${item.version}`)
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#FAFAFA')
      .border({ width: 1, color: '#E5E6EB' })
      .margin(12)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
