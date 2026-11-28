# 评论屏蔽（comment-filter）

在「设置 → 插件」里管理本机评论屏蔽规则：总开关、是否也过滤楼主、逐条关键词/正则规则的启停与删除。
规则只存在本机，不联网。

## 文件

- `manifest.json`：清单，`script` 指向本目录的 `plugin.lua`。
- `plugin.lua`：`screen(ctx)` / `action(ctx, id, data)`。

## 界面

- `list`：总开关、`也过滤楼主` 两个开关行；下面是每条规则（标题 = 规则内容，副标题 = 类型 · 状态）。
  规则行左侧开关切换启用状态，点击整行（destructive）二次确认后删除。
- `form`：规则内容 + 类型（`keyword` / `regex`）。
- `actions`：新增规则（primary）。

## 动作约定

- `action(ctx, "toggle", { key, value })`：`key` 为 `master` / `filterOp` / 规则 id。
- `action(ctx, "add", { pattern, type, key = "add" })`：表单字段随按钮一起提交。
- `action(ctx, "delete", { rowId })`。

## 用到的宿主 API

| API | 用途 |
|---|---|
| `ctx.api.filter.list()` | 规则数组 `{id, pattern, type, enabled}`（`type` = `keyword`/`regex`） |
| `ctx.api.filter.settings()` | `{master, filterOp}`（列表 API 不返回全局开关，故单独读取） |
| `ctx.api.filter.add(pattern, type)` | 新增，返回 `{ok, error?}` |
| `ctx.api.filter.setEnabled(id, enabled)` | 单条启停 |
| `ctx.api.filter.remove(id)` | 删除单条 |
| `ctx.api.filter.setMaster(enabled)` | 屏蔽总开关 |
| `ctx.api.filter.setFilterOp(enabled)` | 也过滤楼主 |
| `ctx.confirm(message) -> bool` | 删除前确认 |
| `ctx.toast(message)` | 轻提示 |

## 安装

当前 App 的「本地安装」读取单个 JSON，`script` 需为 Lua 源码；请把 `plugin.lua` 内联到
`manifest.json` 对应条目的 `script` 字段后导入（或使用后续的目录安装器）。
