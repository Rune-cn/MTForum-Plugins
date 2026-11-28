-- MCP 服务（mcp-server）
--
-- 数据/控制：ctx.api.mcp.*（需要 ui 权限）
-- 动作：
--   toggle    行内开关（key = enabled）；点行体也走 toggle，会按当前状态取反
--   savePort  表单里的端口 + 「保存端口」按钮
--
-- 服务本身由宿主控制：插件只写偏好，socket 生命周期属于 McpServerController。

local DEFAULT_PORT = 8765

local function statusText(status)
    if not status.enabled then
        return "已关闭。打开后只监听 127.0.0.1，本机任何应用都能读取这些工具。"
    end
    if status.running then
        return "运行中 · http://127.0.0.1:" .. tostring(status.port) .. "/mcp"
    end
    if status.message ~= nil and status.message ~= "" then
        return "已开启但没能监听：" .. status.message .. "（换个端口试试）"
    end
    return "正在启动 · 端口 " .. tostring(status.port)
end

local function toolsText(tools)
    if #tools == 0 then
        return "工具清单为空。"
    end
    local lines = {}
    for _, tool in ipairs(tools) do
        table.insert(lines, "• " .. tool.name .. " — " .. tool.description)
    end
    return "只读工具（共 " .. tostring(#tools) .. " 个）：\n" .. table.concat(lines, "\n")
end

function screen(ctx)
    local status = ctx.api.mcp.status()
    local tools = ctx.api.mcp.tools()

    return {
        title = "MCP 服务",
        sections = {
            {
                kind = "text",
                text = statusText(status),
            },
            {
                kind = "list",
                rows = {
                    {
                        id = "enabled",
                        title = "启用 MCP 服务",
                        subtitle = "只读、无鉴权、只绑本机回环（127.0.0.1）",
                        toggle = { key = "enabled", value = status.enabled },
                        actionId = "toggle",
                    },
                },
            },
            {
                kind = "form",
                fields = {
                    {
                        key = "port",
                        label = "端口（1024–65535）",
                        value = tostring(status.port),
                        placeholder = tostring(DEFAULT_PORT),
                    },
                },
            },
            {
                kind = "actions",
                buttons = {
                    { id = "savePort", label = "保存端口", primary = true },
                },
            },
            {
                kind = "note",
                text = "改端口后宿主会重新监听；端口被占用时状态行会给出原因。\n" ..
                    "按规则 38：服务只读，不提供发帖、回复、私信或改设置。",
            },
            {
                kind = "note",
                text = toolsText(tools),
            },
        },
    }
end

function action(ctx, id, data)
    if id == "toggle" then
        local want
        if data.value == nil then
            -- 点行体（数据里没有 value）：按当前状态取反，而不是默认关。
            want = not ctx.api.mcp.status().enabled
        else
            want = data.value == true
        end
        ctx.api.mcp.setEnabled(want)
        ctx.toast(want and "已开启 MCP 服务" or "已关闭 MCP 服务")
    elseif id == "savePort" then
        local port = tonumber(data.port or "")
        if port == nil then
            ctx.toast("端口必须是数字")
            return
        end
        if ctx.api.mcp.setPort(port) then
            ctx.toast("端口已保存：" .. tostring(port))
        else
            ctx.toast("端口不合法（1024–65535）")
        end
    end
end
