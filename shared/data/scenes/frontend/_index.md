# L1 · frontend 层索引

本层共 8 条。按任务类型读下方 topic 分片；全部都要看时读本文件即可。

> 本文件由 `detail install` 从 JSON 渲染，勿手改。

## P0

- 文本输入框必须明确 maxlength，并与后端字段长度一致（`fe-input-maxlength`）
  触发：input、textarea、maxlength、表单、v-model
- 搜索框必须防抖（默认 300ms），卸载时清理 timer（`fe-search-debounce`）
  触发：搜索、input、防抖、debounce、change
- 下拉框默认值必须显式定义，区分「未选择」与「空值」（`fe-select-default`）
  触发：select、下拉、el-select、v-model、默认值
- 必填项前端校验与后端校验双写，错误提示贴近字段（`fe-form-required`）
  触发：form、表单、必填、rules、校验
- 列表默认分页，禁止一次性拉全量（`fe-list-pagination`）
  触发：table、列表、分页、el-table、pageSize
- 提交/保存按钮必须有 loading 态防重复点击（`fe-button-loading`）
  触发：button、提交、保存、loading、防重复

## P1

- 列表/表格空态必须有明确展示，不能是空白（`fe-empty-state`）
  触发：empty、空态、列表、表格、暂无数据
- 日期选择器必须明确格式（yyyy-MM-dd）与默认值（`fe-date-format`）
  触发：date、日期、picker、时间选择、format

