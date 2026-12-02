# improvement-ai

WorkBuddy 个人技能配置，用于跨机器迁移。换机器后 clone + 跑一次 `install.sh` 即可恢复。

## SYNERGOI

希腊语 συνεργός 的复数，「一同工作者」—— 这套开发流水线的形态：多个 fresh-context 子智能体各持一段，靠磁盘产物交接，合为一次交付。

`openspec-*` 定契约，`sdd-orchestrator` 编排执行，`ts-*` 提供各阶段规范。入口仲裁见下文「流程选用」。

## 技能

| 分组 | 技能 | 作用 |
|---|---|---|
| SYNERGOI 开发流水线（OpenSpec 主导 + SDD 接力） | `openspec-explore` / `openspec-propose` | 需求澄清与规划，产出 proposal / spec delta / design / tasks |
| | `openspec-apply-change` / `openspec-archive-change` | 实施与归档（接力模式下实施交 SDD，archive 收尾） |
| | `openspec-update-change` / `openspec-sync-specs` | 变更更新与 spec 同步 |
| | `sdd-orchestrator` | 接力执行：详设 → 波次并行 → 交叉评审 → 集成审计 → 提交 |
| | `ts-overview` | 阶段一：PRD → 后端概设 + 前端概设 + UI 原型 |
| | `ts-design` | 阶段二：概设 → 详细设计 DDD |
| | `ts-design-review` | 设计评审门禁，出 Critical 清单 |
| | `ts-implement` | 阶段三：按设计编码 + 自检 |
| | `ts-code-review` | 阶段四：分级代码审查报告 |
| | `ts-frontend-design` | 独立高保真视觉稿（真组件拼的 Vue SFC） |
| | `ts-components` | 组件库查询与代码生成 |
| 测试 | `ui-test-runner` | 跑 Excel 用例库 → UI 自动化 → 通过/失败报告 |
| 环境 | `project-map` | 仓库索引：路径、启动命令、端口 |
| 工具 | `grill-me` | 反问到底，压力测试方案 |
| 工具 | `detail` + `install-universal.sh` | 跨工具全局开发易错清单：一处收录，扇出到 Claude Code / Cursor / Trae / WorkBuddy / AGENTS.md |

## 结构

```
skills/<name>/          技能独有文件（SKILL.md + 该技能特有的 references）
shared/references/      7 个 ts 技能共用的一份 rules / templates / assets
install.sh              部署：复制技能 + 注入 shared
sync-back.sh            回同步：本机 → 仓库，自动剔除公共文件
shared/data/            开发易错清单唯一数据源（detail CLI 读写）
scripts/detail          清单 CLI：add/list/hit/rm/sync
scripts/install-universal.sh  清单扇出：渲染锚点块写入各工具全局规则
```

ts 系列原先每个技能各带一份完全相同的 `references`（同一份内容复制 7 份），改一处要改七处。现在只存 `shared/` 一份，部署时注入。

公共部分统一到 `shared/references/`，各技能目录里只剩独占文件：`ts-components` 的 `code-generation.md`、`ts-frontend-design` 的 5 个 `recipes/`。

`rules/coding-standard.md` 与 `rules/vue-standard.md` 曾出现两种版本（模块 hook `use{Module}` 与 `useTable` 的分叉），现已统一采用模块 hook 版。

## 跨工具全局易错清单（detail）

一处收录开发细节（输入框 maxlength、搜索防抖、下拉默认值等），扇出到各 AI 工具的全局规则入口，**任何工具启动即自动生效，不依赖技能触发**。

数据源：`shared/data/dev-checklist.json`。在线维护 = 在 GitHub 网页改此文件；本地改完 push 即可。

```bash
./scripts/detail add "规则文本" --scene frontend --severity P0   # 收录
./scripts/detail list [--scene frontend] [--top] [--archived]     # 查看（--top 按命中数）
./scripts/detail hit <id>                                         # 又踩到一次，命中数 +1（自动 refresh）
./scripts/detail rm <id>                                          # 删除
./scripts/detail refresh                                          # 晋升高频项 / 归档过期项
./scripts/detail restore <id>                                     # 恢复已归档项
./scripts/detail sync                                             # pull + refresh + 重装扇出
./scripts/detail install                                          # 只重装扇出
```

### 晋升与衰减

`detail refresh` 自动执行，`hit` 与 `sync` 也会触发。三态：`P0` / `P1` / `archived`。

| 条件 | 动作 |
|---|---|
| P1 且 `hits >= 3` | 升为 P0 |
| 有命中史、180 天未再命中 | 归档 |
| 从未命中、创建满 365 天 | 归档（防止半年内清空预防性规则） |
| 对归档项执行 `hit` | 自动复活为原级别，命中数 +1 |

归档项从所有工具入口剔除，但保留在 JSON 中，可 `detail list --archived` 查看、`detail restore <id>` 恢复。阈值写在 `scripts/detail` 顶部 `PROMOTE_AT / STALE_DAYS / NEVER_DAYS`，按需改。

扇出目标（锚点块包裹，只替换标记区间，不碰原有内容）：

| 工具 | 入口 |
|---|---|
| Claude Code | `~/.claude/rules/dev-checklist.md` |
| Cursor | `~/.cursor/rules/dev-checklist.mdc` |
| Trae | `~/.trae/user_rules/dev-checklist.md` |
| 通用兜底 | `~/AGENTS.md` |
| WorkBuddy | `~/.workbuddy/user-*/MEMORY.md`（自动注入每次会话） |

`add/hit/rm/refresh/restore` 会自动重装扇出。`detail sync` 从远端拉取后 refresh + 重装；换机器 clone 后跑一次 `./scripts/install-universal.sh` 即全工具就位。

WorkBuddy 的块插在 MEMORY.md 顶部「协作要点」之后（第 15 行），不是追加末尾 —— 末尾会被注入截断丢掉。

注意：`~/.claude/CLAUDE.md` 在亿赛通环境下是密文，故 Claude Code 走官方的 `~/.claude/rules/` 用户级目录，不动该文件。

## 部署

```bash
git clone git@github.com:wzp123321/improvement-ai.git
cd improvement-ai && ./install.sh && ./scripts/install-universal.sh
```

`install.sh` 对每个技能：先复制到 `~/.workbuddy/skills/`（同名目录备份到 `~/.workbuddy/skills-backup-<时间戳>/`），再把 `shared/references/` 注入进去，技能自有同名文件优先、不覆盖。

OpenSpec 系列依赖全局 CLI（`openspec`，v1.14.1）；未安装时技能会在 project check 处停下并提示，不会自动初始化。

### 流程选用（入口仲裁）

| 场景 | 走哪套 |
|---|---|
| 新需求，未指定流程 | `openspec-explore` → `openspec-propose`（规划），确认后说「执行」→ `sdd-orchestrator` 接力 |
| 用户明说「跑编排 / 按 SDD 走」 | `sdd-orchestrator` 全流程 |
| OpenSpec 产物已确认，说「执行 / 开始实现」 | SDD 接力模式（从详设起，跳过需求澄清） |

接力边界：OpenSpec 的 `design.md` 只读作上游契约；`tasks.md` 由 OpenSpec 独占，SDD 只出 `waves.md` 标波次；进度唯一真源是 `openspec status --change <name> --json`，不写 `.sdd/state.json`。

部署后**重启 WorkBuddy** 才会索引新技能。

注意：仓库里的 `skills/` 不能直接当技能用 —— `references` 是部署时补齐的。

## 维护

| 场景 | 做法 |
|---|---|
| 改某个技能的 SKILL.md | 直接改 `skills/<name>/SKILL.md`，push |
| 改公共规范（rules / templates） | 只改 `shared/references/` 一处，push，重新跑 `install.sh` |
| 本机改完要回流 | `./sync-back.sh`，逐字节相同于 shared 的文件会被自动剔除 |
| 新增技能 | 目录复制进 `skills/`，独有文件留在里面，公共部分并入 `shared/` |
