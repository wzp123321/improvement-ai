# improvement-ai

多平台个人技能配置（WorkBuddy / DeepSeek Harness / Claude Code / CodeBuddy / Trae），用于跨机器迁移。换机器后 clone + 跑一次 `install.sh` 即可恢复。

## SYNERGOI

希腊语 συνεργός 的复数，「一同工作者」—— 这套开发流水线的形态：多个 fresh-context 子智能体各持一段，靠磁盘产物交接，合为一次交付。

`openspec-*` 定契约，`sdd-orchestrator` 编排执行，`ts-*` 提供各阶段规范。入口仲裁见下文「流程选用」。

## 技能

| 分组 | 技能 | 作用 |
|---|---|---|
| SYNERGOI 开发流水线（OpenSpec 主导 + SDD 接力） | `openspec-explore` / `openspec-propose` | 需求澄清与规划，产出 proposal / spec delta / design / tasks |
| | `openspec-apply-change` / `openspec-archive-change` | 实施与归档（接力模式下实施交 SDD，archive 收尾） |
| | `openspec-update-change` / `openspec-sync-specs` | 变更更新与 spec 同步 |
| | `sdd-orchestrator` | 接力执行：详设 → 波次并行 → 交叉评审 → 集成审计 → 提交；支持轻量接力（≤3 路 + 任务包锚点化 + 即时回写，质量门不变） |
| | `ts-overview` | 阶段一：PRD → 后端概设 + 前端概设 + UI 原型 |
| | `ts-design` | 阶段二：概设 → 详细设计 DDD |
| | `ts-design-review` | 设计评审门禁，出 Critical 清单 |
| | `ts-implement` | 阶段三：按设计编码 + 自检 |
| | `ts-code-review` | 阶段四：分级代码审查报告 |
| | `ts-frontend-design` | 独立高保真视觉稿（Element Plus / Element Plus X 真组件拼的 Vue SFC） |
| | `ts-components` | Element Plus / Element Plus X 组件 API 核实与代码生成 |
| 测试 | `ui-test-runner` | 跑 Excel 用例库 → UI 自动化 → 通过/失败报告 |
| 环境 | `project-map` | 仓库索引：路径、启动命令、端口 |
| 工具 | `grill-me` | 反问到底，压力测试方案 |
| 工具 | `reframe` | 从原始描述和文件出发，用专业词汇重新框定问题，找到更准确的需求表达 |
| 工具 | `sharpen` | 把任务做深而不是做大，补足方法、原型验证与外部验收标准 |
| 工具 | `improvement-ai` + `install-universal.sh` | 跨工具全局开发易错清单：一处收录，扇出到 Claude Code / Cursor / Trae / WorkBuddy / AGENTS.md |

## 结构

```
skills/<name>/          技能独有文件（SKILL.md + 该技能特有的 references）
shared/references/      7 个 ts 技能共用的一份 rules / templates / assets
install.sh              部署：复制技能 + 注入 shared
sync-back.sh            回同步：本机 → 仓库，自动剔除公共文件
shared/data/            开发易错清单唯一数据源（improvement-ai CLI 读写）
scripts/detail          清单 CLI 内部实现：add/list/hit/rm/sync（对外命令名 improvement-ai）
scripts/install-universal.sh  清单扇出：渲染锚点块写入各工具全局规则
```

ts 系列原先每个技能各带一份完全相同的 `references`（同一份内容复制 7 份），改一处要改七处。现在只存 `shared/` 一份，部署时注入。

公共部分统一到 `shared/references/`，各技能目录里只剩独占文件：`ts-components` 的 `code-generation.md`、`ts-frontend-design` 的 6 个 `recipes/`。

前端底座为 **Element Plus**（`el-*` 组件 + `--el-*` 主题变量），AI 场景使用 **Element Plus X**（`vue-element-plus-x`）。设计系统见 `shared/references/design-systems/element-plus/DESIGN.md`；列表页采用「单行工具行 + 表格内部滚动 + 分页常驻」的紧凑后台布局，屏型配方见 `skills/ts-frontend-design/references/recipes/`。

`rules/coding-standard.md` 与 `rules/vue-standard.md` 曾出现两种版本（模块 hook `use{Module}` 与 `useTable` 的分叉），现已统一采用模块 hook 版。

## 跨工具全局易错清单（improvement-ai）

一处收录开发易错细节，扇出到各 AI 工具的全局规则入口，**任何工具启动即自动生效，不依赖技能触发**。

**清单从零开始**：仓库不预置任何规则。只有可复用、非显然、会重复踩的坑才收录——一次性 bug、需求文档已写明的规则、单一项目特有约定都不进。收录后自动进对应分片，P0 条目自动进 L0 常驻块。

### 日常开发：不用碰命令行

**打开编译器后什么都不用做。** 规则已在 5 个工具的全局入口里，模型启动自动加载 L0（触发表 + 已收录的 P0），不需要你敲命令、不需要@、不需要装插件。

实际发生的事：

1. 你打开 WorkBuddy / Claude Code / Cursor / Trae / 任何读 AGENTS.md 的工具，直接提需求。
2. 模型启动时看到 L0 块（触发表 + 已收录 P0；未收录时只有触发表）。
3. 任务涉及具体层时，模型按触发表自己读分片 —— 写表单读 `frontend/form.md`，写接口读 `backend/api.md`，评审 PRD 读 `product/scope.md`。**不需要你指路**。
4. 分片里每条带触发关键词和命中数，高频项排前面。

清单为空时 L0 只有触发表，模型读不到任何条目；收录第一条后立刻生效。

只有四种情况才需要命令行：**收录新细节**、**推送/拉取**、**查状态**、**换机器重装**。

```
收录新坑 → improvement-ai add
推到 GitHub / 拉别人的改动 → improvement-ai publish / improvement-ai pull（sync 是别名）
看条数和未推送改动 → improvement-ai status
换电脑 → clone + install-universal.sh
日常写代码 → 什么都不用做
```

### 三级加载结构

| 级别 | 内容 | 何时进模型上下文 |
|---|---|---|
| L0 | 触发表 + 命中数最高的 P0 条目 | 每次会话自动注入 |
| L1 | `scenes/<scene>/_index.md` | 任务涉及该层，模型自己读 |
| L2 | `scenes/<scene>/<topic>.md` | 命中触发关键词，模型自己读 |
| L3 | archived | 不加载，保留在 JSON |

好处：清单为空时常驻只有一张触发表；条目变多也不会稀释注意力——P0 取命中数最高的一批进 L0，其余留分片；分片按需读，空分片只有标题和提示。具体条数和上限以 `improvement-ai status` 和 L0 块实际内容为准，本文档不写死计数。

### 命令行（仅收录/同步/维护时用）

**全局可用**：安装器已在 `~/bin/improvement-ai` 生成 wrapper（该目录在 PATH 中），任意目录直接敲 `improvement-ai`，无需 cd 到仓库。换机重装自动更新路径。命令名统一为 `improvement-ai`，无其他别名。

```bash
improvement-ai add "规则文本" --scene frontend --topic form --severity P0   # 收录
improvement-ai list [--scene frontend] [--top] [--archived]     # 查看（--top 按命中数）
improvement-ai hit <id>                                         # 又踩到一次，命中数 +1（自动 refresh）
improvement-ai rm <id>                                          # 删除
improvement-ai refresh                                          # 晋升高频项 / 归档过期项
improvement-ai restore <id>                                     # 恢复已归档项
improvement-ai pull                                             # 拉取：pull --rebase + refresh + 重装扇出（sync 同义）
improvement-ai publish [-m "提交信息"]                          # 推送：提交清单改动 + pull --rebase + push + 重装扇出
improvement-ai status                                           # 条数 / 未提交改动 / 与远端差距
improvement-ai install                                          # 只重装扇出
```

### 晋升与衰减

`improvement-ai refresh` 自动执行，`hit` 与 `sync` 也会触发。三态：`P0` / `P1` / `archived`。

| 条件 | 动作 |
|---|---|
| P1 且 `hits >= 3` | 升为 P0 |
| 有命中史、180 天未再命中 | 归档 |
| 从未命中、创建满 365 天 | 归档（防止半年内清空预防性规则） |
| 对归档项执行 `hit` | 自动复活为原级别，命中数 +1 |

归档项从所有工具入口剔除，但保留在 JSON 中，可 `improvement-ai list --archived` 查看、`improvement-ai restore <id>` 恢复。阈值写在 `scripts/detail` 顶部 `PROMOTE_AT / STALE_DAYS / NEVER_DAYS`，按需改。

### 分类维度

`--scene` 四层：`frontend` / `backend` / `product` / `common`。

| scene | topic | 触发时机 |
|---|---|---|
| frontend | form / list / interaction | 表单、列表、交互状态 |
| backend | api / data / auth | 接口、数据模型、权限 |
| product | scope / flow / copy / doc | 需求口径、状态流转、文案、文档写作规范 |
| common | common | 跨层通用 |

`improvement-ai add` 不传 `--topic` 时落进 `common` 兜底。新增 topic 需要在 `install-universal.sh` 的 `specs` 列表里加一行并跑 `improvement-ai install`。

### 数据源与扇出

唯一真相源：`shared/data/dev-checklist.json`。在线维护 = GitHub 网页改此文件；本地 `improvement-ai pull` 拉取。

`install-universal.sh` 从 JSON 渲染 L0 块 + 各层分片。L0 块用锚点包裹扇出到下面 5 个入口，只替换标记区间，不碰原有内容：

| 工具 | 入口 |
|---|---|
| Claude Code | `~/.claude/rules/dev-checklist.md` |
| Cursor | `~/.cursor/rules/dev-checklist.mdc` |
| Trae | `~/.trae/user_rules/dev-checklist.md` |
| 通用兜底 | `~/AGENTS.md` |
| WorkBuddy | `~/.workbuddy/user-*/MEMORY.md`（自动注入每次会话） |

`add/hit/rm/refresh/restore` 会自动重装扇出（含分片），但**不碰 git**。推送必须显式 `improvement-ai publish`——它只提交清单相关文件（`shared/data/`、`scripts/`），不会把你其他未提交的改动带上。`pull`（`sync` 同义）拉取后 refresh + 重装；两者都会临时 stash 无关未提交改动，拉完还原，避免 `pull --rebase` 被挡。换机器 clone 后跑一次 `./scripts/install-universal.sh` 即全工具就位。

### 开箱验证（各工具首次用）

收录一条真实条目后验证（仓库不预置测试条目）：

```bash
improvement-ai add "测试：表单必填项前端后端都要校验" --scene frontend --topic form --severity P0
```

然后打开任一工具，问「**开发易错清单里 P0 有哪些？**」——模型应列出刚收录那条，说明 L0 已加载。再问「**写表单要注意什么？**」——模型应读 `frontend/form.md` 给出该条目，说明分片路径通了。验证完 `improvement-ai rm <id>` 删掉测试条目。

| 工具 | 验证方式 |
|---|---|
| WorkBuddy | 新开会话直接问（自动注入 MEMORY.md）。不生效就重启 WorkBuddy |
| Claude Code | `claude` 启动后问；或 `cat ~/.claude/rules/dev-checklist.md` 看块 |
| Cursor | 新会话问；或看 `~/.cursor/rules/dev-checklist.mdc` |
| Trae | 新会话问；或看 `~/.trae/user_rules/dev-checklist.md` |
| 其他 | 看 `~/AGENTS.md` 是否被工具读取 |

路径硬编码在 L0 块里（本机 `D:/workspace/.../shared/data/scenes/`），换机器必须重装，否则模型会去旧路径找分片。

WorkBuddy 的块插在 MEMORY.md 顶部「协作要点」之后（第 15 行），不是末尾 —— 末尾会被注入截断丢掉。

注意：`~/.claude/CLAUDE.md` 在亿赛通环境下是密文，故 Claude Code 走官方的 `~/.claude/rules/` 用户级目录，不动该文件。

## 验证时机（编码期不校验，打包时统一校验）

规则见 `shared/references/rules/verification-scheduling.md`。用户明确要求：**开发过程中不做类型检查，开发完成后打包时统一校验，报错到那时再修**。

- **开发阶段一律不跑、也不放到后台提前跑** typecheck / 编译 / lint / build / 测试；不因改了文件、完成模块或进入下一波而顺手跑一次。实现子代理只写代码并做静态自检，评审只读 diff 和证据，波次推进不以运行校验为前提。
- **开发完成后进入打包 / 集成验证阶段**：优先执行项目既有打包命令（打包脚本自带 typecheck / lint 就直接用其退出码），由验证负责人统一跑一次；报错此时再修，改完重跑，直到最终快照退出码为 0。
- 打包阶段前后端互不依赖可并发；同一工程不要并发跑会抢 `target/` / `dist/` 的命令。同一代码快照 + 同一命令已通过的不重复跑；**退出码 0 才算通过，硬门不降级。**

已同步到 `sdd-orchestrator`（验证时机、真实构建门、轻量接力、效率红线）、`ts-implement`（Step 3 与编码门禁）、`ts-code-review`（只做静态审查）、`design-standard` 及 `coding-standard` / `hard-gate`。

## 部署

```bash
git clone git@github.com:wzp123321/improvement-ai.git
cd improvement-ai && ./install.sh --target all && ./scripts/install-universal.sh
```

`install.sh` 用法：

```bash
bash install.sh                    # 默认 --target workbuddy，部署到 ~/.workbuddy/skills/
bash install.sh --target dsh       # DeepSeek Harness：~/.dsh/skills/
bash install.sh --target claude    # Claude Code：~/.claude/skills/
bash install.sh --target codebuddy # CodeBuddy：~/.codebuddy/skills/
bash install.sh --target trae      # Trae 国内版：~/.trae-cn/skills/
bash install.sh --target trae-intl # Trae 海外版：~/.trae/skills/
bash install.sh --target all       # 以上全部
```

Trae 国内版读 `~/.trae-cn/skills/`，海外版读 `~/.trae/skills/`；`--target trae` 默认安装到国内版（本机在用），海外版用 `trae-intl`。

`install.sh` 对每个技能：先把目标目录里的同名技能备份到 `<skills 目录>-backup-<时间戳>/`（目录被占用时降级为文件级覆盖），再复制 `skills/<name>/`，然后把 `shared/references/` 注入进去（技能自有同名文件优先、不覆盖）。全程走明文通道写出并逐文件复验；部署后各客户端重启或新开会话才会索引新技能。

OpenSpec 系列依赖全局 CLI（`openspec`，v1.14.1）；未安装时技能会在 project check 处停下并提示，不会自动初始化。

### 流程选用（入口仲裁）

| 场景 | 走哪套 |
|---|---|
| 新需求，未指定流程 | `openspec-explore` → `openspec-propose`（规划），确认后说「执行」→ `sdd-orchestrator` 接力 |
| 用户明说「跑编排 / 按 SDD 走」 | `sdd-orchestrator` 全流程 |
| OpenSpec 产物已确认，说「执行 / 开始实现」 | SDD 接力模式（从详设起，跳过需求澄清） |
| OpenSpec 产物已确认，说「轻量接力 / 轻量执行」 | 轻量接力（同接力模式起点；单波 ≤3 路、任务包带读取锚点、每路完成即时回写 tasks 与 `.sdd/STATUS.md`；集成审计 / 构建门 / 运行时实测 / 卡点④ 不降级） |

接力边界：OpenSpec 的 `design.md` 只读作上游契约；`tasks.md` 由 OpenSpec 独占，SDD 只出 `waves.md` 标波次；进度唯一真源是 `openspec status --change <name> --json`，不写 `.sdd/state.json`；轻量接力的 `.sdd/STATUS.md` 只是派生摘要缓存，冲突时以真源为准。

注意：仓库里的 `skills/` 不能直接当技能用 —— `references` 是部署时补齐的。

## 维护

| 场景 | 做法 |
|---|---|
| 改某个技能的 SKILL.md | 直接改 `skills/<name>/SKILL.md`，push |
| 改公共规范（rules / templates） | 只改 `shared/references/` 一处，push，重新跑 `install.sh` |
| 本机改完要回流 | `./sync-back.sh`，逐字节相同于 shared 的文件会被自动剔除 |
| 新增技能 | 目录复制进 `skills/`，独有文件留在里面，公共部分并入 `shared/` |
