# L2 · frontend/interaction

按触发关键词命中本分片时读；未命中不必读。

> 本文件由 `detail install` 从 JSON 渲染，勿手改。

## P0

- 搜索框必须防抖（默认 300ms），卸载时清理 timer（`fe-search-debounce`）
  触发：搜索、input、防抖、debounce、change
- 提交/保存按钮必须有 loading 态防重复点击（`fe-button-loading`）
  触发：button、提交、保存、loading、防重复

