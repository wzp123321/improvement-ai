# L2 · frontend/form

按触发关键词命中本分片时读；未命中不必读。

> 本文件由 `detail install` 从 JSON 渲染，勿手改。

## P0

- 文本输入框必须明确 maxlength，并与后端字段长度一致（`fe-input-maxlength`）
  触发：input、textarea、maxlength、表单、v-model
- 下拉框默认值必须显式定义，区分「未选择」与「空值」（`fe-select-default`）
  触发：select、下拉、el-select、v-model、默认值
- 必填项前端校验与后端校验双写，错误提示贴近字段（`fe-form-required`）
  触发：form、表单、必填、rules、校验

## P1

- 日期选择器必须明确格式（yyyy-MM-dd）与默认值（`fe-date-format`）
  触发：date、日期、picker、时间选择、format

