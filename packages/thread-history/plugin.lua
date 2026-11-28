-- 浏览历史（thread-history）
--
-- 数据：ctx.api.history.*
-- 动作：点击行 action("open") 打开帖子；底部 action("clear") 二次确认后清空。
-- 说明：Lua 沙箱没有 os/date，所以时间由宿主在 visitedAtText 里预先格式化好。

function screen(ctx)
    local items = ctx.api.history.list()
    local rows = {}
    for _, item in ipairs(items) do
        local title = item.title
        if title == nil or title == "" then
            title = "#" .. tostring(item.tid)
        end
        local subtitle = item.forum or ""
        local visited = item.visitedAtText or ""
        if visited ~= "" then
            if subtitle ~= "" then
                subtitle = subtitle .. " · " .. visited
            else
                subtitle = visited
            end
        end
        table.insert(rows, {
            id = tostring(item.tid),
            title = title,
            subtitle = subtitle,
            actionId = "open",
        })
    end

    local sections = {}
    if #rows == 0 then
        table.insert(sections, { kind = "note", text = "还没有浏览记录。" })
    else
        table.insert(sections, { kind = "list", rows = rows })
    end
    table.insert(sections, {
        kind = "actions",
        buttons = {
            { id = "clear", label = "清空浏览历史", destructive = true },
        },
    })
    return { title = "浏览历史", sections = sections }
end

function action(ctx, id, data)
    if id == "open" then
        local tid = tonumber(data.rowId or "")
        if tid == nil then
            return
        end
        local title = ""
        for _, item in ipairs(ctx.api.history.list()) do
            if item.tid == tid then
                title = item.title or ""
                break
            end
        end
        ctx.nav.openThread(tid, title)
    elseif id == "clear" then
        if ctx.confirm("确定清空全部浏览历史？") then
            ctx.api.history.clear()
            ctx.toast("已清空浏览历史")
        end
    end
end
