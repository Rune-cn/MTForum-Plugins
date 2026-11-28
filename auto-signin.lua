-- SPDX-License-Identifier: GPL-3.0-only
-- 自动签到插件：每次启动调用一次；站点对「今天已签到」返回 CDATA 文案，脚本据此跳过。

local function signIn(ctx)
  local logged = false
  pcall(function() logged = ctx.forum.isLoggedIn() end)
  if not logged then
    ctx.log("未登录，跳过自动签到")
    return
  end
  local ok, result = pcall(function() return ctx.forum.signIn() end)
  if not ok or result == nil then
    ctx.log("签到调用失败: " .. tostring(result))
    return
  end
  local message = tostring(result.message or "")
  ctx.log("签到返回: " .. message)
  if string.find(message, "已签到") ~= nil then
    return
  end
  if result.ok then
    ctx.toast(message)
  end
end

function main(ctx)
  signIn(ctx)
end

function onAppStart(ctx)
  signIn(ctx)
end
