import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { WorkItem } from '../model/DrawModel';
import { loadWorkList, deleteWork } from '../utils/StorageUtil';

@Entry
@Component
struct Index {
  @State workList: WorkItem[] = [];
  private context: common.Context = getContext(this) as common.Context;

  // 页面每次显示时刷新列表（含从编辑页返回）
  onPageShow(): void {
    this.workList = loadWorkList(this.context);
  }

  // 新建作品，跳转编辑页（workId 为空）
  private goCreate(): void {
    router.pushUrl({ url: 'pages/EditPage', params: { workId: '' } });
  }

  // 打开已有作品继续编辑
  private goEdit(workId: string): void {
    router.pushUrl({ url: 'pages/EditPage', params: { workId: workId } });
  }

  // 删除作品
  private onDelete(workId: string): void {
    deleteWork(this.context, workId);
    this.workList = loadWorkList(this.context);
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text('轻绘创意画板')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
        Blank()
        Button('新建作品')
          .backgroundColor('#3366FF')
          .onClick((): void => { this.goCreate(); })
      }
      .width('100%')
      .padding(16)

      // 作品列表
      if (this.workList.length === 0) {
        Column() {
          Text('暂无作品，点击右上角「新建作品」开始创作')
            .fontSize(15)
            .fontColor('#999999')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          ForEach(this.workList, (item: WorkItem): void => {
            ListItem() {
              Row() {
                Column() {
                  Text(item.name)
                    .fontSize(18)
                    .fontWeight(FontWeight.Medium)
                  Text(`元素 ${item.elementList.length} 个 · ${item.createTime}`)
                    .fontSize(13)
                    .fontColor('#999999')
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Button('编辑')
                  .backgroundColor('#3366FF')
                  .margin({ right: 8 })
                  .onClick((): void => { this.goEdit(item.workId); })
                Button('删除')
                  .backgroundColor('#FF4D4F')
                  .onClick((): void => { this.onDelete(item.workId); })
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#F5F6F8')
              .borderRadius(12)
            }
          }, (item: WorkItem): string => item.workId)
        }
        .layoutWeight(1)
        .padding({ left: 16, right: 16, bottom: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
