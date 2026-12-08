import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { WorkItem } from '../model/DrawModel';

// 持久化存储 Key
const STORE_NAME: string = 'light_draw_store';
const WORK_LIST_KEY: string = 'work_list';

// 取得 Preferences 实例
function getPref(context: common.Context): preferences.Preferences {
  return preferences.getPreferencesSync(context, { name: STORE_NAME });
}

// 读取全部作品列表；无数据时返回空数组
export function loadWorkList(context: common.Context): WorkItem[] {
  const pref: preferences.Preferences = getPref(context);
  const raw: string = pref.getSync(WORK_LIST_KEY, '') as string;
  if (!raw) {
    return [];
  }
  try {
    return JSON.parse(raw) as WorkItem[];
  } catch (e) {
    return [];
  }
}

// 整体写入作品列表
export function saveWorkList(context: common.Context, list: WorkItem[]): void {
  const pref: preferences.Preferences = getPref(context);
  pref.putSync(WORK_LIST_KEY, JSON.stringify(list));
  pref.flush();
}

// 新增或更新一个作品（按 workId 匹配）
export function saveWork(context: common.Context, work: WorkItem): void {
  const list: WorkItem[] = loadWorkList(context);
  const idx: number = list.findIndex((item: WorkItem): boolean => item.workId === work.workId);
  if (idx >= 0) {
    list[idx] = work; // 已存在则更新
  } else {
    list.unshift(work); // 新作品置顶
  }
  saveWorkList(context, list);
}

// 根据 workId 加载作品
export function getWorkById(context: common.Context, workId: string): WorkItem | undefined {
  const list: WorkItem[] = loadWorkList(context);
  return list.find((item: WorkItem): boolean => item.workId === workId);
}

// 删除指定作品
export function deleteWork(context: common.Context, workId: string): void {
  const list: WorkItem[] =
    loadWorkList(context).filter((item: WorkItem): boolean => item.workId !== workId);
  saveWorkList(context, list);
}
