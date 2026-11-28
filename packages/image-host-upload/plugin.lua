-- SPDX-License-Identifier: GPL-3.0-only
-- MT 图床上传：从插件存储读取 base64 图片，上传后把 BBCode 存回 lastBBCode。

function main(ctx)
  local base64 = ctx.storage.get("pendingImageBase64")
  if base64 == nil or base64 == "" then
    ctx.toast("没有待上传的图片（pendingImageBase64 为空）")
    return
  end
  local ok, result = pcall(function()
    return ctx.imageHost.uploadBase64(base64, "plugin-image.png")
  end)
  if not ok or result == nil then
    ctx.log("上传调用失败: " .. tostring(result))
    return
  end
  if not result.ok then
    ctx.log("上传失败: " .. tostring(result.message))
    ctx.toast("上传失败: " .. tostring(result.message))
    return
  end
  ctx.storage.set("lastBBCode", result.bbcode)
  ctx.storage.set("pendingImageBase64", "")
  ctx.toast("已上传，BBCode 已保存到 lastBBCode")
  ctx.log("BBCode: " .. tostring(result.bbcode))
end
