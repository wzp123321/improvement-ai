# L2 · common 跨层通用

任何写码任务都适用。

> 本文件由 `detail install` 从 JSON 渲染，勿手改。

## P0

- 错误提示面向用户，禁止暴露堆栈（`common-error`）
  触发：异常、Exception、错误提示、堆栈、try

## P1

- 异步操作必须有加载态与失败态（`common-loading`）
  触发：异步、loading、请求、失败、axios
- 新增接口必须考虑权限与越权（`common-permission`）
  触发：权限、鉴权、越权、tenant、用户

