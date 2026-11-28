// SPDX-License-Identifier: GPL-3.0-only
// 自动签到插件：onAppStart 每次启动执行一次，main 供设置页「运行」手动触发。
function main(ctx) {
  return signIn(ctx);
}

function onAppStart(ctx) {
  return signIn(ctx);
}

function signIn(ctx) {
  if (!ctx.forum.isLoggedIn()) {
    ctx.log("未登录，跳过自动签到");
    return;
  }
  var now = new Date();
  var today = now.getFullYear() + "-" + (now.getMonth() + 1) + "-" + now.getDate();
  if (ctx.storage.get("lastSignInDate") === today) {
    ctx.log("今天已经签到过，跳过");
    return;
  }
  var result = ctx.forum.signIn();
  ctx.log("签到返回: " + result.message);
  if (result.ok) {
    ctx.storage.set("lastSignInDate", today);
    ctx.toast(result.message);
  }
}
