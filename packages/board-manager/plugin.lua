-- 板块管理（board-manager）
--
-- 数据：ctx.api.boards.*（本机设置，不改服务器）
-- 动作：行内 toggle 切换隐藏；点行体把该板块上移一位。

local function rowsOf(list)
    local rows = {}
    for index, board in ipairs(list) do
        local hidden = board.hidden == true
        local status = "第 " .. tostring(index) .. " 位"
        if hidden then
            status = status .. " · 已隐藏"
        end
        table.insert(rows, {
            id = tostring(board.fid),
            title = board.name,
            subtitle = status,
            toggle = { key = "hidden", value = hidden },
            actionId = "moveUp",
        })
    end
    return rows
end

function screen(ctx)
    local result = ctx.api.boards.list()
    if result == nil or result.ok ~= true then
        return {
            title = "板块管理",
            sections = {
                { kind = "note", text = "读取板块失败：" .. tostring(result and result.message or "未知原因") },
            },
        }
    end
    local boards = result.boards or {}
    local sections = {
        { kind = "note", text = "点一行把它上移一位；右侧开关控制是否在首页宫格显示。改动只在本机生效。" },
    }
    if #boards == 0 then
        table.insert(sections, { kind = "note", text = "还没有拿到板块列表（先联网打开一次首页）。" })
    else
        table.insert(sections, { kind = "list", rows = rowsOf(boards) })
    end
    return { title = "板块管理", sections = sections }
end

function action(ctx, id, data)
    if id == "toggle" then
        local fid = tonumber(data.rowId or "")
        if fid == nil then
            return
        end
        local hidden = data.value == true
        if not ctx.api.boards.setHidden(fid, hidden) then
            ctx.toast("保存失败")
        end
    elseif id == "moveUp" then
        local fid = tonumber(data.rowId or "")
        if fid == nil then
            return
        end
        local result = ctx.api.boards.list()
        if result == nil or result.ok ~= true then
            ctx.toast("读取板块失败")
            return
        end
        local position = nil
        for index, board in ipairs(result.boards or {}) do
            if board.fid == fid then
                position = index
            end
        end
        if position == nil or position <= 1 then
            return
        end
        if not ctx.api.boards.move(fid, position - 2) then
            ctx.toast("排序失败")
        end
    end
end
