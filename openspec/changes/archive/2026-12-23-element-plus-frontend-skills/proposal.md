# Proposal

## Why

当前技能库的前端规范绑定天溯私有组件库（`@tiansu/ts-web-package`、`te-*` 组件、`tsweb` CLI、`tiansu-web` 设计系统），而实际项目使用 Vue 3 + Element Plus + Element Plus X。规范与项目底座错位，多智能体开发时各页面只能各自发挥，直接表现为风格不统一、装饰性小标题泛滥、布局失控；编码规范也只有文字要求，没有可执行的检查门，类似函数声明风格的问题必然漏过。

## What Changes

- 删除 `shared/references/design-systems/tiansu-web/` 及全部 Te 专用设计资产，替换为 Element Plus 设计系统说明：`--el-*` 主题变量为唯一值源，`vue-element-plus-x` 仅用于 AI 场景组件。
- 重写 `skills/ts-frontend-design/`（含配方）与 `skills/ts-components/`：基于 Element Plus / Element Plus X 的组件选型、API 核实与页面原型生成；新增 AI 对话页与 AI 嵌入业务页配方。
- 重写 `shared/references/assets/prototype-sandbox/` 运行壳，改为引入 Element Plus 与 Element Plus X。
- 清理 `ts-overview`、`ts-design`、`ts-design-review`、`ts-implement`、`ts-code-review`、`sdd-orchestrator` 及 `shared/references/rules/**`、`templates/**`、`hard-gate.md`、README 中的 Te 引用与“禁用 el- 组件”等冲突条款。
- 补齐硬门：SDD 派发前端任务时附带屏型与必须沿用的配方；`ts-implement` 的遵循清单增加视觉契约；`ts-code-review` 增加截图对照配方的视觉检查项；可机器判定的风格问题（如函数声明风格、硬编码主题值）走 lint 门。
- 不改变技能名称 `ts-*`，只改内容与描述，避免一次性断开交叉引用。
- **BREAKING**：不再为天溯 Te 项目提供前端规范支持。

## Capabilities

### New Capabilities

- `element-plus-design-system`: 基于 Element Plus 主题的设计语言、屏型配方、AI 场景组合、组件 API 核实与原型生成契约。
- `frontend-quality-gates`: SDD 与 ts-* 在派活、实现、评审阶段对设计契约和编码规范的可验证门禁。

### Modified Capabilities

（无）

## Impact

- 技能：`skills/ts-overview/`、`ts-design/`、`ts-design-review/`、`ts-implement/`、`ts-code-review/`、`ts-frontend-design/`、`ts-components/`、`sdd-orchestrator/`。
- 共享资产：`shared/references/design-systems/`、`rules/`、`templates/`、`hard-gate.md`、`assets/prototype-sandbox/`、`assets/open-design/` 中引用 Te 的部分。
- 文档：`README.md` 的 Te 技能说明。
- 无运行时代码与依赖变更；`install.sh` 的部署结构不变。
