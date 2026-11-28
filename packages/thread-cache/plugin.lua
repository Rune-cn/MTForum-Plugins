-- 帖子缓存（thread-cache）
--
-- 数据：ctx.api.cache.*
-- 动作：toggle 打开/关闭缓存；clear 二次确认后清空。

local function fmt_bytes(value)
    local n = value or 0
    if n >= 1048576 then
        return string.format("%.1f MB", n / 1048576)
    end
    if n >= 1024 then
        return string.format("%.1f KB", n / 1024)
    end
    return tostring(n) .. " B"
end

function screen(ctx)
    local stats = ctx.api.cache.stats()
    local sections = {}

    table.insert(sections, {
        kind = "text",
        text = "已缓存 " .. tostring(stats.count) .. " 条，占用 " .. fmt_bytes(stats.bytes) .. "。",
    })
    table.insert(sections, {
        kind = "list",
        rows = {
            {
                id = "enabled",
                title = "启用帖子缓存",
                subtitle = "关闭后既不写入也不读取缓存",
                toggle = { key = "enabled", value = stats.enabled },
            },
        },
    })
    table.insert(sections, { kind = "note", text = "只在帖子加载失败时才会回退到缓存。" })
    table.insert(sections, {
        kind = "actions",
        buttons = { { id = "clear", label = "清空缓存", destructive = true } },
    })

    return { title = "帖子缓存", sections = sections }
end

function action(ctx, id, data)
    if id == "toggle" then
        ctx.api.cache.setEnabled(data.value == true)
    elseif id == "clear" then
        if ctx.confirm("确定清空全部帖子缓存？") then
            ctx.api.cache.clear()
            ctx.toast("已清空缓存")
        end
    end
end
