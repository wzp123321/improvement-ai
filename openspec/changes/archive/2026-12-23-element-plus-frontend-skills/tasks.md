# Tasks

## 1. 设计系统底座

- [x] 1.1 删除 `shared/references/design-systems/tiansu-web/` 全部文件，新增 `shared/references/design-systems/element-plus/DESIGN.md`，写清 `--el-*` 主题变量为唯一值源、紧凑列表页语法（单行工具行 + 表格内部滚动）、反 AI 味清单、Element Plus X 的 AI 场景边界；验证：`design-systems/` 下只剩 `element-plus/`，文档含 `--el-` 且无 `--te-`、`tiansu`。
- [x] 1.2 重写 `skills/ts-components/SKILL.md` 与 `references/code-generation.md` 为 Element Plus / Element Plus X 组件核实流程：说明按已安装版本查官方文档或类型定义，保留禁止凭记忆写 API，删除 `tsweb`；验证：grep 无 `tsweb`、`@tiansu`、`te-`，示例均为 `el-*` 或 Element Plus X 组件。
- [x] 1.3 重写 `shared/references/assets/prototype-sandbox/`（`main.ts`、`README.md` 及相关配置）为 Element Plus + Element Plus X 运行壳：引入 `element-plus`、`element-plus/dist/index.css` 与 `vue-element-plus-x`；验证：静态核对 import 与两者官方安装示例一致，grep 无 `tiansu`、`ts-web-package`。

## 2. 前端设计技能与屏型配方

- [x] 2.1 重写 `skills/ts-frontend-design/SKILL.md`：改为 Element Plus + Element Plus X 原型生成流程，保留“真组件、真实构建渲染、五态、样式边界、截图自检”，删除 Te 专属条款；验证：frontmatter 描述与正文均无 `te-`、`tiansu`、`tsweb`。
- [x] 2.2 重写 `recipes/list-page.md` 为 Element Plus 列表管理页配方，按用户参考截图定型：应用壳（顶栏/侧栏/多页签）由现有框架提供，内容区为业务页签（可选）→ 单行工具行（左业务区块标题，右搜索/筛选/次操作/主操作）→ `el-table` → 右下 `el-pagination`；明确表格固定表头、内部滚动、分页始终可见，新增/编辑 `el-dialog` + `el-form`；验证：正文只引用 `el-*` 组件，包含工具行与表格内部滚动的明确规则。
- [x] 2.3 重写 `recipes/detail-page.md` 并新增 `recipes/form-page.md`；验证：两份文件存在且含适用边界、骨架、区域→组件、状态与自检清单，无 Te 组件名。
- [x] 2.4 重写 `recipes/dashboard.md` 为 Element Plus 看板配方（`el-card` + `el-statistic`，图表为允许自建区域）；验证：文件存在，明确指标卡、页头、明细区与空错态用法，无 Te 组件名。
- [x] 2.5 新增 `recipes/ai-chat.md` 与 `recipes/ai-embed.md`：前者直接参考 Element Plus X 官方对话示例的组件组合与默认交互（会话栏 → 消息气泡列表 → 输入框，思考链内嵌），不另造气泡/输入框样式，组件名按项目安装版本核实（v1/v2 可能不同）；后者规定普通业务页用 `el-drawer` / 侧栏 / 弹层承载 AI；验证：两文件存在，组件名与 Element Plus X 文档一致，不含 Te 引用。
- [x] 2.6 删除 Te 专用的 `recipes/runbook.md` 与 `recipes/finance-report.md`，并检查 `skills/ts-frontend-design/SKILL.md` 中的配方索引只列六份有效配方；验证：`recipes/` 下恰好是 `list-page.md`、`detail-page.md`、`form-page.md`、`dashboard.md`、`ai-chat.md`、`ai-embed.md`。

## 3. 公共规则去 Te 化与编码约定

- [x] 3.1 改写 `shared/references/rules/ui-prototype-standard.md` 与 `hifi-craft.md`：换成 Element Plus 值源与样式边界，补充禁止装饰性 eyebrow/小标题/编号、单页标题区、禁止模板化 AI 视觉套路；验证：grep 无 `te-`、`tiansu`、`tsweb`，且规则包含上述禁止项。
- [x] 3.2 改写 `shared/references/rules/coding-standard.md` 与 `vue-standard.md`：组件优先级改为 Element Plus X → Element Plus → 项目封装；删除禁用 `el-` 条款；写入函数声明默认用 `const` 箭头函数（函数提升/生成器例外）以及 ESLint/stylelint 建议；验证：grep 无 `@tiansu`、`te-`、`el-` 禁用条款，两条规则有明确正反例。
- [x] 3.3 清理 `shared/references/rules/overview-standard.md`、`design-standard.md`、`design-review.md`、`shared/references/hard-gate.md`、`shared/references/templates/*.md` 中的 Te 组件、设计系统、`tsweb` 引用并改为 Element Plus 对应措辞；验证：对这些文件 grep `te-|tiansu|tsweb|ts-web-package` 无命中。
- [x] 3.4 清理 `shared/references/assets/open-design/README.md` 及其他 craft 文档中的 Te 引用（保留通用 craft 正文与许可）；验证：grep 无 `tiansu`、`te-` 组件示例，许可文件仍在。
- [x] 3.5 更新 `README.md` 的技能说明：前端底座为 Element Plus + Element Plus X，删除 Te/天溯组件描述；验证：README 中不再出现 `ts-web-package`、`tiansu-web`。

## 4. 工作流技能迁移

- [x] 4.1 更新 `skills/ts-overview/SKILL.md`：UI 原型改为 Element Plus / Element Plus X 真组件，删除 Te 组件名与设计系统引用；验证：grep 无 `te-`、`tiansu`、`tsweb`。
- [x] 4.2 更新 `skills/ts-design/SKILL.md`：组件优先级、原型映射、`ts-components` 部分改为 Element Plus 口径；验证：grep 无 `@tiansu`、`te-`、`tsweb`。
- [x] 4.3 更新 `skills/ts-design-review/SKILL.md`：视觉纪律改为 Element Plus 设计系统 + Element Plus 配方，并要求核对实现是否沿用原型；验证：grep 无 `tiansu`、`te-`，评审清单含原型/配方核对项。
- [x] 4.4 更新 `skills/ts-implement/SKILL.md`：组件优先级改为 Element Plus / Element Plus X，删除 `el-` 禁用；Step 1 增加 L7 视觉契约（屏型、配方、骨架、视觉禁止项）；验证：grep 无 `tiansu`、`te-`、`tsweb`，L7 段落存在。
- [x] 4.5 更新 `skills/ts-code-review/SKILL.md`：增加截图对照配方的视觉检查与编码约定检查（含函数声明风格）；验证：grep 无 `tiansu`、`te-`，检查清单含视觉项与编码风格项。

## 5. SDD 门禁接入

- [x] 5.1 更新 `skills/sdd-orchestrator/SKILL.md`：Stage 2 前端设计要求读取配方；Stage 4 前端派活契约强制携带屏型、配方路径、固定骨架、设计系统路径、视觉验收清单；Stage 5 增加用户可见页面截图视觉验收门；验证：grep 可定位到这些条款且无 `tiansu`、`te-`。
- [x] 5.2 检查 `sdd-orchestrator` 的交叉评审强制项与状态/波次说明，补上“视觉验收未通过视为阻断”；验证：评审条目中包含视觉验收项。

## 6. 集成验证

- [x] 6.1 执行 Te 残留扫描：对 `skills/ts-*`、`skills/sdd-orchestrator`、`shared/references/{rules,templates,design-systems,hard-gate.md,assets/prototype-sandbox}` 及 `assets/open-design/README.md` grep `te-|tiansu|tsweb|ts-web-package|tiansu-web`；验证：零命中（`ui-test-runner` 与许可证原文不纳入）。
- [x] 6.2 校验链接与配方引用一致：检索所有 `recipes/` 引用，确认六个文件名都真实存在且无指向 runbook/finance-report 的残留；验证：无悬空引用。
- [x] 6.3 运行 `openspec validate "element-plus-frontend-skills" --strict` 与 `git diff --check`；验证：两条命令均通过。
- [x] 6.4 重新通读 `ts-frontend-design`、`ts-implement`、`ts-code-review`、`sdd-orchestrator` 中前端相关段落，确认门禁之间的读写路径一致（原型 → 详设 → 实现 → 评审）且无互相矛盾，并核对列表页配方与用户参考截图一致（工具行同排、表格内部滚动、分页常驻）；验证：走查记录写入变更说明。

## Workflow follow-up

- 通过 `/openspec-apply-change` 按任务实施；全部完成后运行 `/openspec-archive-change` 归档本变更。
