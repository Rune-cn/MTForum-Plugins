-- 评论屏蔽（comment-filter）
--
-- 数据：ctx.api.filter.*
-- 动作：
--   toggle  行内开关：key = master / filterOp / 规则 id，value = 新状态
--   add     顶部表单（pattern / type）+ 新增按钮
--   delete  点击规则行：二次确认后删除
--
-- 规则只存在本机，不联网。

function screen(ctx)
    local rules = ctx.api.filter.list()
    local settings = ctx.api.filter.settings()

    local sections = {}
    table.insert(sections, {
        kind = "list",
        rows = {
            {
                id = "master",
                title = "屏蔽总开关",
                subtitle = "关闭后所有规则都不生效",
                toggle = { key = "master", value = settings.master },
            },
            {
                id = "filterOp",
                title = "也过滤楼主",
                subtitle = "开启后连楼主一起过滤",
                toggle = { key = "filterOp", value = settings.filterOp },
            },
        },
    })

    if #rules == 0 then
        table.insert(sections, { kind = "note", text = "还没有规则。" })
    else
        local rows = {}
        for _, rule in ipairs(rules) do
            local kindText = "关键词"
            if rule.type == "regex" then
                kindText = "正则"
            end
            local stateText = "已停用"
            if rule.enabled then
                stateText = "已启用"
            end
            table.insert(rows, {
                id = rule.id,
                title = rule.pattern,
                subtitle = kindText .. " · " .. stateText,
                toggle = { key = rule.id, value = rule.enabled },
                actionId = "delete",
                destructive = true,
            })
        end
        table.insert(sections, { kind = "list", rows = rows })
    end

    table.insert(sections, {
        kind = "form",
        fields = {
            { key = "pattern", label = "规则内容", placeholder = "关键词或正则" },
            { key = "type", label = "类型", value = "keyword", placeholder = "keyword / regex" },
        },
    })
    table.insert(sections, {
        kind = "actions",
        buttons = { { id = "add", label = "新增规则", primary = true } },
    })

    return { title = "评论屏蔽", sections = sections }
end

function action(ctx, id, data)
    if id == "toggle" then
        local key = data.key
        local value = data.value == true
        if key == "master" then
            ctx.api.filter.setMaster(value)
        elseif key == "filterOp" then
            ctx.api.filter.setFilterOp(value)
        elseif key ~= nil and key ~= "" then
            ctx.api.filter.setEnabled(key, value)
        end
    elseif id == "add" then
        local pattern = data.pattern or ""
        local ruleType = data.type or "keyword"
        if pattern == "" then
            ctx.toast("规则内容不能为空")
            return
        end
        local result = ctx.api.filter.add(pattern, ruleType)
        if result.ok then
            ctx.toast("已添加规则")
        else
            ctx.toast(result.error or "添加失败")
        end
    elseif id == "delete" then
        local ruleId = data.rowId or ""
        if ruleId ~= "" and ctx.confirm("删除这条屏蔽规则？") then
            ctx.api.filter.remove(ruleId)
            ctx.toast("已删除规则")
        end
    end
end
