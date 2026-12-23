# 1. 背景（Background）

# 2. 目标（Goal）

# 3. 阶段一产物（Phase-1 Products）

> 填写业务背景摘要 + 引用阶段一产物路径（后端概设 `overview-be-*.md` + 前端概设 `overview-fe-*.md` 在 `archive-spec/product/` 下；原型 `.vue` 在 `<项目根>/prototype/` 下，交接件 `archive-spec/product/ui-*/_notes.md`），不完整重述。**设计文档逐项落实阶段一产物**：概设契约 + UI 原型（区域→组件/交互/状态覆盖）在 §5 设计方案中逐项实现，每项设计有阶段一产物依据；超出阶段一范围的回到阶段一确认。

# 4. 当前状态（Current State）

# 5. 设计方案（Solution Design）

## 5.1 模块设计

## 5.2 数据模型

## 5.3 API 设计

## 5.4 页面设计

> 读 `<项目根>/prototype/` 下的原型（`.vue`，真 `el-*` 组件组合、AI 场景用 Element Plus X），据此输出组件级布局图（组件名 + 布局），落实页面区域 / 交互 / 状态覆盖。区域→组件的映射已在模板里（`references/rules/ui-prototype-standard.md` §9.1），本阶段在其上补全 Props/Events/数据契约，**不重新选一遍组件**。**并写明该原型的晋升目标**（`prototype/Sxx_页面名.vue` → `src/views/<module>/index.vue`，含需补齐的 `constant.ts` / `hooks/` / `modules/`，`references/rules/vue-standard.md` §3.1）。交接件 `archive-spec/product/ui-*/_notes.md` 的「未决问题」须逐条给出结论。

## 5.5 异常处理

# 6. 设计决策（Design Decisions）

# 7. 方案对比（Alternative Analysis）

# 8. 设计假设（Assumptions）

# 9. 影响范围（Impact Analysis）

# 10. 风险与兼容性（Risks & Compatibility）

# 11. 实施策略（Implementation Strategy）

# 12. 实施计划（Implementation Plan）

# 13. 验收标准（Acceptance Criteria）

# 14. 测试方案（Test Plan）

# 15. 待确认事项（Open Questions）
