# MCP 服务（mcp-server）

把 App 内置的本机回环 MCP 服务器做成一个插件页：查看运行状态、开关、改端口、看工具清单。
App 里已经**没有** MCP 设置页入口（`Route.Mcp` 保留但不可达），这个插件是它唯一的管理面板。

## 文件

- `manifest.json`：清单；`script` 指向本目录的 `plugin.lua`；`permissions: ["ui"]`。
- `plugin.lua`：`screen(ctx)` / `action(ctx, id, data)`。

## 界面

| 区块 | 内容 |
|---|---|
| `text` | 运行状态：已关闭 / 运行中 + 端点 / 已开启但没能监听（带原因）/ 正在启动 |
| `list` | 「启用 MCP 服务」开关（`toggle = {key="enabled"}`；点行体也会按当前状态取反） |
| `form` | 端口输入（默认 `8765`） |
| `actions` | 「保存端口」按钮 |
| `note` | 使用须知 + 只读说明 |
| `note` | 工具清单（`list_boards` / `list_threads` / `get_thread` / `search_threads`） |

## 用到的宿主 API 与权限

| API | 说明 |
|---|---|
| `ctx.api.mcp.status()` | `{enabled, port, running, message}`；`message` 是绑定失败原因 |
| `ctx.api.mcp.setEnabled(bool)` | 只写偏好，socket 由 `McpServerController` 重新对账 |
| `ctx.api.mcp.setPort(port)` | 非法/特权端口返回 `false`，不会写入 |
| `ctx.api.mcp.tools()` | `{ {name, description}, … }` |
| `ctx.toast(message)` | 轻提示 |

权限：**`ui`**（控制宿主功能）。没授权时这些调用返回
`{ok=false, message="缺少权限 ui（请在插件详情里授权）"}`，插件仍留在列表里。

## 安装

当前 App 的「本地安装」读取单个 JSON，`script` 需是 Lua 源码：把 `plugin.lua` 的内容内联到
`manifest.json` 里对应条目的 `script` 字段后导入，或等目录安装器。

## 行为边界（规则 38）

- 只绑 `127.0.0.1`，无鉴权，只读四个工具；
- 插件只写 `mcp_server_enabled` / `mcp_server_port` 两个偏好，不持有 socket；
- 端口被占用时状态行显示宿主给出的原因，改端口即可重试。
