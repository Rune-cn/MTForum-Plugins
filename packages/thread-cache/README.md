# 帖子缓存（thread-cache）

在「设置 → 插件」里查看本机帖子缓存占用、开关缓存、清空缓存。缓存本身由帖子页在加载成功后写入，
本插件只提供查看与控制入口。

## 文件

- `manifest.json`：清单，`script` 指向本目录的 `plugin.lua`。
- `plugin.lua`：`screen(ctx)` / `action(ctx, id, data)`。

## 界面

- `text`：`已缓存 N 条，占用 X`。
- `list`：启用帖子缓存开关。
- `note`：只在加载失败时回退缓存。
- `actions`：清空缓存（destructive）。

## 用到的宿主 API

| API | 用途 |
|---|---|
| `ctx.api.cache.stats()` | `{count, bytes, enabled}` |
| `ctx.api.cache.setEnabled(bool)` | 开/关缓存 |
| `ctx.api.cache.clear()` | 清空缓存 |
| `ctx.confirm(message) -> bool` | 清空前确认 |
| `ctx.toast(message)` | 轻提示 |

## 安装

当前 App 的「本地安装」读取单个 JSON，`script` 需为 Lua 源码；请把 `plugin.lua` 内联到
`manifest.json` 对应条目的 `script` 字段后导入（或使用后续的目录安装器）。
