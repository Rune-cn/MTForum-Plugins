# MTForum 插件仓库

MT 论坛客户端（MTForum）的插件源。App 里「设置 → 插件」填 `Rune-cn/MTForum-Plugins`（分支 `main`）即可看到下面的插件。

| 插件 | 说明 |
|---|---|
| 自动签到 `auto-signin` | 启动时检查，当天没签就调用 `ctx.forum.signIn()`，签过就跳过 |
| 图床上传 `image-host-upload` | 读取插件存储里的 `pendingImageBase64`，上传到 MT 图床并保存 BBCode |

## plugins.json 格式

```json
{
  "schemaVersion": 1,
  "plugins": [
    { "id": "auto-signin", "name": "自动签到", "version": "1.0.0",
      "description": "…", "script": "auto-signin.js", "enabledByDefault": false }
  ]
}
```

## 脚本 API（ctx）

- `ctx.log(msg)` / `ctx.toast(msg)`
- `ctx.storage.get(key)` / `ctx.storage.set(key, value)`
- `ctx.forum.signIn()` → `{ok, message}`；`ctx.forum.isLoggedIn()`
- `ctx.imageHost.uploadBase64(base64, filename)` → `{ok, bbcode, message}`
- `ctx.http.get(path)` / `ctx.http.postForm(path, obj)`（带登录 Cookie 与 acw 签名）

脚本需定义 `function main(ctx)`；可选 `function onAppStart(ctx)`，App 启动后自动执行。

**安全提示**：插件能读取你的论坛会话，只安装你信任的脚本。
