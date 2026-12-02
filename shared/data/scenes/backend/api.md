# L2 · backend/api

按触发关键词命中本分片时读；未命中不必读。

> 本文件由 `detail install` 从 JSON 渲染，勿手改。

## P0

- 入参必须校验必填与长度，不能只信前端（`be-api-validate`）
  触发：Controller、DTO、接口、入参、@Valid
- 分页接口必须有 pageSize 上限（`be-page-size`）
  触发：分页、pageSize、PageHelper、list

