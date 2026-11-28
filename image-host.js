// SPDX-License-Identifier: GPL-3.0-only
// MT 图床（img.binmt.cc）上传：从插件存储读取 base64 图片，上传后保存 BBCode。
function main(ctx) {
  var base64 = ctx.storage.get("pendingImageBase64");
  if (!base64) {
    ctx.toast("没有待上传的图片（pendingImageBase64 为空）");
    return;
  }
  var result = ctx.imageHost.uploadBase64(base64, "plugin-image.png");
  if (!result.ok) {
    ctx.toast("上传失败: " + result.message);
    ctx.log("上传失败: " + result.message);
    return;
  }
  ctx.storage.set("lastBBCode", result.bbcode);
  ctx.storage.set("pendingImageBase64", "");
  ctx.toast("已上传，BBCode 已保存到 lastBBCode");
  ctx.log("BBCode: " + result.bbcode);
}
