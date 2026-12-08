# 轻绘创意画板（LightDraw）

## 一、项目介绍

轻绘创意画板是一款可视化创意编辑应用。用户可在画布上添加矩形、圆形、文字元素，自由拖动、改色、缩放、编辑文字并删除，画布实时预览；作品保存到本地后，关闭应用重新打开仍可加载并继续编辑。

## 二、功能说明

- **作品列表**：展示全部作品名称、元素数量、保存时间；支持新建、编辑、删除。
- **画布编辑**：
  - 添加矩形、圆形、文字元素；
  - 点选元素，手指拖动改变位置；
  - 选择颜色填充 / 改文字颜色；
  - 放大、缩小选中元素；
  - 修改文字内容；
  - 删除选中元素；
  - 撤销：基于历史快照栈，回退上一步编辑操作；
  - 橡皮擦：切换橡皮擦模式后，点击元素即可擦除该元素。
- **数据持久化**：作品信息通过 Preferences 本地存储，重启应用后自动恢复。
- **页面导航**：首页与编辑页双向跳转，支持新建与继续编辑两种入口。

## 三、开发环境

| 项目 | 说明 |
| ---- | ---- |
| IDE | DevEco Studio |
| 开发语言 | ArkTS |
| UI 框架 | ArkUI（声明式） |
| 模型 | Stage 模型 |
| 数据存储 | Preferences（@kit.ArkData） |
| 运行设备 | HarmonyOS 模拟器 / 真机（API 11 及以上） |

## 四、运行方式

1. 在 DevEco Studio 中新建 Empty Ability（Stage，ArkTS）工程。
2. 将 `entry/src/main/ets/` 下的 `model、utils、pages、components` 拷入工程同名目录。
3. 用 `entry/src/main/resources/base/profile/main_pages.json` 覆盖工程同名文件。
4. 连接模拟器或真机，点击 Run 运行。

## 五、运行截图

### 1. 首页作品列表

![首页作品列表](assets/home.png)

### 2. 画布编辑页

![画布编辑页](assets/edit.png)

### 3. 保存后重启恢复

![保存后重启恢复](assets/restore.png)

### 4. 运行演示录屏

[点击查看运行演示录屏](assets/demo.mp4)

## 六、项目结构

```
entry/src/main/ets/
├── model/DrawModel.ets            // 元素、作品数据模型
├── utils/StorageUtil.ets          // Preferences 持久化接口封装
├── components/DrawElementView.ets // 元素渲染组件
└── pages/
    ├── Index.ets                  // 首页：作品列表管理
    └── EditPage.ets               // 编辑页：画布编辑与保存
```

## 七、个人信息

- GitHub 账号：hyf-224
- GitHub 仓库地址：https://github.com/hyf-224/LightDraw
