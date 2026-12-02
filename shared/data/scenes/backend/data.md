# L2 · backend/data

按触发关键词命中本分片时读；未命中不必读。

> 本文件由 `detail install` 从 JSON 渲染，勿手改。

## P0

- 状态/类型必须用枚举，禁止魔法数字（`be-enum`）
  触发：enum、枚举、状态、类型、常量

## P1

- 时间字段必须明确时区与格式（`be-time-zone`）
  触发：LocalDateTime、时间、时区、日期、@JsonFormat

