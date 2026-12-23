# Design

## Context

- 本仓库是多平台技能配置仓库：`skills/<name>/` 放技能独有文件，`shared/references/` 是公共规范，`install.sh` 部署时把两者拼到每个技能目录。
- 当前前端能力（`ts-frontend-design`、`ts-components`、`ts-overview`、`ts-design`、`ts-design-review`、`ts-implement`、`ts-code-review`）与公共规则、模板、`design-systems/tiansu-web/`、`prototype-sandbox/` 全部以天溯 Te 组件库为前提。
- 实际项目栈是 Vue 3 + Element Plus + Element Plus X（`vue-element-plus-x`）。Element Plus X 提供 AI 场景组件，视觉继承 Element Plus 设计体系。
- 多智能体由 `sdd-orchestrator` 编排：Stage 4 每个模块一个 fresh-context 子智能体，只给 slice；现有门禁只覆盖存在性、非占位、契约吻合与运行时行为，未覆盖视觉与编码风格。
- OpenSpec 根目录由本次变更初始化；本变更只产出规划产物，不修改技能文件。

## Goals / Non-Goals

**Goals:**

- 把前端设计底座换为 Element Plus 主题 + Element Plus X 场景组件，清掉 Te 资产与引用。
- 给列表、详情、表单、看板、AI 对话、AI 嵌入六类页面提供固定配方。
- 把设计契约与编码规范接入 SDD 派活、实现清单、代码评审三道门。

**Non-Goals:**

- 不改后端流程、OpenSpec 流程、`sdd-orchestrator` 的总体编排结构。
- 本变更不交付业务项目代码，也不改任何业务仓库的 ESLint 配置；只在技能中规定“必须有 lint 门”的做法与建议规则。
- 不处理 `ui-test-runner` 的 HLMS 专用选择器（它不属于前端设计技能）。
- 不重命名 `ts-*` 技能，不保留 Te 兼容分支。

## Decisions

### D1. 原地改造，不改技能名
保留 `ts-*` 名称只改内容与 frontmatter 描述。理由：交叉引用分布在多个 SKILL、README、`sdd-orchestrator` 和安装脚本，改名会扩大改动面且不影响能力。备选“统一改名”留到内容稳定后单列一次变更。

### D2. 设计系统落位与值源
- 删除 `shared/references/design-systems/tiansu-web/` 全部文件。
- 新增 `shared/references/design-systems/element-plus/DESIGN.md`：只写页面语法、主题变量使用规则、反 AI 味清单与 AI 场景边界，**不放色值快照或另一份 tokens.css**。Element Plus 的 `--el-*` 运行时变量即唯一值源；项目若覆盖主题，以项目覆盖值为准。
- 不把 Element Plus 官方文档整包搬进仓库；需要细节时让智能体按已安装版本核对官方文档或类型定义。

### D3. 组件核实方式替代 `tsweb`
Element Plus 没有 `tsweb` 这种离线元数据 CLI。`ts-components` 改为：
1. 读项目安装的 `element-plus` / `vue-element-plus-x` 版本；
2. 用与版本一致的官方文档，或 `node_modules` 内的类型定义核实 props/events/slots；
3. 以类型检查与真实构建作为兜底验证；
4. 无法核实时停止并记录待确认项。
禁止凭记忆写 API 的原则保留。备选“自建离线组件索引”成本高且容易过期，不做。

### D4. 配方收敛为六类
`skills/ts-frontend-design/references/recipes/` 最终提供：`list-page`、`detail-page`、`form-page`、`dashboard`、`ai-chat`、`ai-embed`。删除 Te 专用的 `runbook`、`finance-report`（需要时可作为独立配方另行添加）。每份配方固定：适用范围、值源与组件核实、页面骨架、区域→组件、状态、反 AI 味检查、自检清单。
- 管理页：以用户提供的参考截图为基准——顶栏、左侧导航、多页签由现有应用壳提供，页面只填内容区：业务页签（可选）→ **单行工具行**（左：真实业务区块标题；右：搜索框、筛选项、次操作、主操作）→ `el-table` → 右下 `el-pagination`；新增/编辑走 `el-dialog` + `el-form`。工具行不拆成多张卡片，不加 hero/说明卡。**表格固定表头、内部滚动**（通过 `el-table` 的高度或弹性容器约束实现），分页始终可见，不因长列表把分页顶出屏幕或让整页跟着滚动。
- 详情：页头 → `el-descriptions` → `el-tabs`（明细子区）；编辑走弹窗/抽屉或独立表单页。
- 表单页：页头 → 分组 `el-form` → 底部操作条；校验与错误提示由 Element Plus 表单能力承担。
- 看板：页头 → `el-card` + `el-statistic` 指标行 → 明细区；图表区为唯一允许自建视觉的区域。
- AI 对话：**直接照 Element Plus X 官方对话示例的组件组合与默认交互**：会话栏 → 消息气泡列表（内嵌思考链组件）→ 底部输入框；不另造气泡/输入框/会话栏样式。组件名以项目已安装大版本为准（v1 的 `Sender` 与 v2 的 `XSender` 等命名不同，必须按 `package.json` 与已安装类型定义核实）。
- AI 嵌入：普通业务页坚持原屏型，AI 交互放 `el-drawer` / 侧栏 / 弹层。

### D5. 反 AI 味规则进入公共层
`hifi-craft.md` 增加：禁止装饰性 eyebrow 小标签、全大写小标题、装饰性编号、每区强加的 section heading；一个页面只有一个页面标题区；禁止渐变 hero、玻璃卡片、同质圆角卡片网格、左侧彩边瓷砖、emoji 图标、编造指标。品牌无关的 `assets/open-design/craft/` 原文保留（含许可），只清掉 Te 专属引用。

### D6. 原型与运行壳
`assets/prototype-sandbox/` 改为 Element Plus 引入（含 `element-plus/dist/index.css`、中文 locale，按项目 `main.ts` 的既有引法抄），并为此项目已有的 `vue-element-plus-x` 预留引入方式。`ts-frontend-design` 仍要求原型落 `<项目根>/prototype/`，用项目 node_modules 构建并看过截图；禁止写 `src/`。

### D7. 门禁接入点
- `sdd-orchestrator`：Stage 2 前端设计必须产出/引用配方；Stage 4 前端派活包的“约束”段强制包含屏型、配方路径、骨架、设计系统路径、视觉验收清单；Stage 5 增加用户可见页面的截图视觉验收门（由独立评审子代理或用户确认，通过需附截图与逐项结论）。
- `ts-implement`：Step 1 的 L1–L6 清单后增加 L7 视觉契约（页型、配方、骨架、禁止项）。
- `ts-code-review`：增加视觉检查（截图对照配方）与编码约定检查（含函数声明风格）。
- `ts-design-review`：校验设计是否说明使用原型与配方，而不是重新选组件。
- 可机器判定的约定（函数声明风格、命名大小写、禁止裸色值、导入顺序）写进 `coding-standard.md` / `vue-standard.md` 并给出 ESLint / stylelint 建议；技能要求项目必须实际跑 lint，无 lint 时降级人工逐项核对并记录。函数声明风格默认约定为 `const` 箭头函数（需要函数提升或生成器函数时允许 `function`，评审注明原因）。

### D8. Te 引用清理验收
完成后对 `skills/ts-*`、`skills/sdd-orchestrator`、`shared/references/{rules,templates,design-systems,hard-gate.md,assets/prototype-sandbox}`（以及 `open-design` 说明文档）执行 grep，确认不存在 `te-`、`tiansu`、`ts-web-package`、`tsweb`、`tiansu-web`、`el-` 禁用条款。`ui-test-runner` 与历史归档不在此次清理范围。

## Risks / Trade-offs

- [Element Plus X 为社区组件库、版本 API 可能变化] → 技能只引用其公开组件名与场景用法，要求以项目安装版本的类型定义/文档核实；配方给出用途描述而非固化 props 列表。
- [项目覆盖了 Element Plus 主题，文档中的默认值不适用] → 设计系统只认运行时 `--el-*` 变量与项目覆盖值，不写死色值。
- [视觉验收增加多智能体流程成本] → 只对用户可见页面变更执行；机器可判定的交给 lint，人工/子代理只看截图与清单。
- [硬门过严可能误伤合理页面] → 允许“由用户明确接受的偏差”记录在案；配方内写明可自建区域（如图表）的边界。
- [清理不彻底遗留 Te 引用] → 以 D8 的 grep 清单作为完成检查项；发现残留即阻断。
- [“ts”前缀有歧义（看起来像天溯/Typescript）] → 本次保留名称避免断引用，后续单独改名。

## Migration Plan

1. 删除 `design-systems/tiansu-web/`，新增 `design-systems/element-plus/DESIGN.md`。
2. 重写 `ts-frontend-design`（SKILL + 六份配方）与 `ts-components`，重写 `prototype-sandbox` 运行壳。
3. 清理并改写 `shared/references/rules/**`、`templates/**`、`hard-gate.md`、`assets/open-design/README.md` 中的 Te 内容。
4. 更新 `ts-overview`、`ts-design`、`ts-design-review`、`ts-implement`、`ts-code-review`、`sdd-orchestrator` 的组件名、技能引用与门禁条款；同步 `README.md`。
5. 按 D8 做 grep 验收，并运行 `openspec validate` 与现有脚本做自检。

回滚：本次是技能文档与静态资产改动，可用 git revert 恢复；无数据迁移、无运行依赖变更。已通过 `install.sh` 部署的旧副本需重新安装新版本覆盖。
