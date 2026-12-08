import { DrawElement } from '../model/DrawModel';

@Component
export struct DrawElementView {
  @Prop element: DrawElement;
  @Prop selected: boolean;
  onSelect: (id: string) => void = (): void => {};
  onMove: (id: string, x: number, y: number) => void = (): void => {};
  onDown: (id: string) => void = (): void => {};

  private startX: number = 0;
  private startY: number = 0;
  private baseX: number = 0;
  private baseY: number = 0;

  build() {
    Stack() {
      if (this.element.type === 'rect') {
        Rect({ width: this.element.width, height: this.element.height })
          .fill(this.element.color)
      } else if (this.element.type === 'circle') {
        Circle({ width: this.element.width, height: this.element.height })
          .fill(this.element.color)
      } else {
        Text(this.element.content ?? '文本')
          .fontSize(this.element.fontSize ?? 16)
          .fontColor(this.element.color)
      }
    }
    .position({ x: this.element.x, y: this.element.y })
    .width(this.element.width)
    .height(this.element.height)
    .border(this.selected ? { width: 2, color: '#FF3366', style: BorderStyle.Dashed } :
      { width: 0, color: Color.Transparent })
    .onTouch((event: TouchEvent): void => {
      if (event.type === TouchType.Down) {
        this.startX = event.touches[0].x;
        this.startY = event.touches[0].y;
        this.baseX = this.element.x;
        this.baseY = this.element.y;
        this.onDown(this.element.id);
        this.onSelect(this.element.id);
      } else if (event.type === TouchType.Move) {
        const dx = event.touches[0].x - this.startX;
        const dy = event.touches[0].y - this.startY;
        this.onMove(this.element.id, this.baseX + dx, this.baseY + dy);
      }
    })
  }
}
