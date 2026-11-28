# 浏览历史（thread-history）

在「设置 → 插件」里以**声明式界面**展示本机（设备本地、不联网）打开过的帖子，按最近访问倒序。
点击一行打开对应帖子，底部可以清空历史。

## 文件

- `manifest.json`：清单。`script` 指向本目录的 `plugin.lua`（包格式为「清单 + 脚本文件」）。
- `plugin.lua`：定义 `screen(ctx)` 与 `action(ctx, id, data)`。

## 界面

- `list` 行：标题 = 帖子标题（空则 `#tid`），副标题 = 板块 · 访问时间；点击动作 `open`。
- `actions`：清空历史（destructive）。

## 用到的宿主 API

| API | 用途 |
|---|---|
| `ctx.api.history.list()` | 读取历史，返回 `{tid, title, forum, visitedAt, visitedAtText}` 数组 |
| `ctx.api.history.clear()` | 清空全部历史 |
| `ctx.nav.openThread(tid, title)` | 打开帖子页 |
| `ctx.confirm(message) -> bool` | 二次确认 |
| `ctx.toast(message)` | 轻提示 |

> `visitedAtText` 是宿主预先格式化好的时间；Lua 沙箱没有 `os`/`date`，脚本不要自己格式化时间。

## 安装

当前 App 的「本地安装」读取**单个 JSON 文件**，其中 `script` 必须是 Lua 源码文本。
本包按「清单 + plugin.lua 分离」的包格式发布；直接导入时请把 `plugin.lua` 的内容内联到
`manifest.json` 里对应条目的 `script` 字段（或使用后续的目录安装器）。
