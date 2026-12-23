# Verification Record

- Change: `element-plus-frontend-skills`
- Date: 2026-12-23
- 输入基准：`proposal.md`、两份 spec、`design.md`、`tasks.md`、用户提供的列表页参考截图与 AI 对话说明。

## 1. Te 残留扫描（任务 6.1）

扫描范围：`skills/ts-components`、`ts-design`、`ts-design-review`、`ts-frontend-design`、`ts-implement`、`ts-overview`、`ts-code-review`、`skills/sdd-orchestrator`、`shared/references/rules`、`templates`、`design-systems`、`hard-gate.md`、`assets/prototype-sandbox`、`assets/open-design/README.md`。

命令（`git grep` 可读取透明加密后的工作区文本）：

```bash
git grep -i -n -E '\bte-|tiansu|tsweb|ts-web-package|tiansu-web|\bTe\b|天溯|TeLayout|@tiansu' -- <上述范围>
```

结果：**0 命中**。

已知不在本次范围、仍保留 Te 字样的文件（按 design.md D8 的边界）：

- `skills/ui-test-runner/SKILL.md`、`skills/ui-test-runner/references/hard-gate.md`（HLMS 测试专用技能）；
- `shared/references/assets/open-design/LICENSES/LICENSE-CRAFT.txt`（上游许可 / 出处说明）。

## 2. 配方链接一致性（任务 6.2）

- `skills/ts-frontend-design/references/recipes/` 实际文件：`list-page.md`、`detail-page.md`、`form-page.md`、`dashboard.md`、`ai-chat.md`、`ai-embed.md`，共 6 份。
- 全仓 `recipes/<name>.md` 引用均解析到上述 6 份之一，无缺失。
- `git grep -n -E 'runbook|finance-report' -- skills shared README.md install.sh sync-back.sh`：0 命中。

## 3. 命令校验（任务 6.3）

```text
openspec validate "element-plus-frontend-skills" --strict  → Change 'element-plus-frontend-skills' is valid
git diff --check                                         → exit 0
```

对未跟踪的新文件另用 `git diff --no-index --check -- /dev/null <file>` 抽查，无空白错误输出。

## 4. 端到端走查（任务 6.4）

按「原型 → 详设 → 实现 → 评审」逐段核对：

| 环节 | 读取 / 写入 | 核对结果 |
|---|---|---|
| 原型入口 | `ts-frontend-design` → `references/recipes/` 六份配方 | 屏型判定 → 配方 → 骨架 → 自检；Step 6 自检含列表页内部滚动与截图 |
| 原型交接 | `prototype/*.vue` + `archive-spec/product/ui-*/_notes.md` | `_notes.md` 五节：页面清单 / 区域→组件 / `--el-*` token / 待替换占位 / 未决问题 |
| 详细设计 | `ts-design` §2.4 | 读原型组件映射，不重新选组件；记录晋升目标；`--el-*` 口径 |
| 设计评审 | `ts-design-review` Step 4 + Review Gate | 核对是否沿用原型与配方、是否出现装饰性小标题 / 渐变等 |
| 实施前 | `ts-implement` Step 1 | 新增 L7 视觉契约（屏型、配方、骨架、禁止项）；示例与组件 API 核实改为 Element Plus / Element Plus X |
| 实现自检 | `ts-implement` Implement Gate | 增加沿用 L7、未覆盖组件外观、列表页内部滚动的检查 |
| 代码评审 | `ts-code-review` Step 2 + Review Gate | 视觉检查（截图对照配方）与编码约定（箭头函数 / lint）均为必查项 |
| SDD 编排 | `sdd-orchestrator` Stage 2 / 4 / 5 + 交叉评审 ⑤ | 派活契约携带五项设计契约；视觉验收门为硬门；未通过为阻断 |

**列表页配方对照参考截图**：

- 顶栏 / 左侧导航 / 多页签由应用壳提供，页面不重建；
- 内容区：业务页签（可选）→ 单行工具行（左侧真实业务区块标题；右侧搜索 / 筛选 / 次操作 / 主操作）→ `el-table` → 右下 `el-pagination`；
- 表格固定表头、主体内部滚动，分页始终可见——已写入 DESIGN.md、`ui-prototype-standard.md` §3.3/§11、`list-page.md` §1/§5、`ts-implement` L7、`ts-code-review` 视觉检查、`sdd-orchestrator` 派活契约与视觉验收门；
- AI 对话：直接参考 Element Plus X 官方对话示例（会话栏 → 消息流 → 输入框，思考链内嵌），不另造气泡 / 输入框，组件名按安装版本核实——已写入 DESIGN.md §5、`ai-chat.md`、`ai-embed.md`、`ts-implement`、`ts-code-review`、`sdd-orchestrator`。

## 5. 说明与限制

- 本仓库是技能配置仓库，不含业务项目源码或已安装的 Element Plus / Element Plus X，因此本次只做静态文档与引用一致性验证，**未实际构建页面原型**；实际构建 / 渲染 / 截图验收在具体业务项目按改后的技能执行。
- `el-statistic` 等组件名已对照 Element Plus 官方文档核实；Element Plus X 版本差异（例如 `Sender` / `XSender`）已写成「按项目安装版本核实」的硬要求，而不是写死某一版本的组件名。
- 未提交 git commit；`.dsh-acl-recovery/` 是修复工作区权限时生成的诊断备份 / 报告，不属本变更。
