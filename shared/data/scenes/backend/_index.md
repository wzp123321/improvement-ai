# L1 · backend 层索引

本层共 4 条。按任务类型读下方 topic 分片；全部都要看时读本文件即可。

> 本文件由 `detail install` 从 JSON 渲染，勿手改。

## P0

- 入参必须校验必填与长度，不能只信前端（`be-api-validate`）
  触发：Controller、DTO、接口、入参、@Valid
- 状态/类型必须用枚举，禁止魔法数字（`be-enum`）
  触发：enum、枚举、状态、类型、常量
- 分页接口必须有 pageSize 上限（`be-page-size`）
  触发：分页、pageSize、PageHelper、list

## P1

- 时间字段必须明确时区与格式（`be-time-zone`）
  触发：LocalDateTime、时间、时区、日期、@JsonFormat

