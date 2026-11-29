# 板块管理

调整首页宫格的板块顺序与隐藏状态（只写本机偏好，不动服务器）。

- 点一行：该板块上移一位
- 右侧开关：在首页宫格/发帖选择器中隐藏或显示
- 依赖 API：`ctx.api.boards.list/move/setHidden`，权限 `ui` + `session`
