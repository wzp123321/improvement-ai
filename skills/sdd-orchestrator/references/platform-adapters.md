# 平台能力映射（编排器跨平台适配）

本编排器只描述**抽象能力**，具体派发接口由所在平台提供。下表是当前已知平台的映射关系；
遇到新平台时，先探测平台是否具备「派子智能体 + 跑命令 + 读写文件」三项能力，再决定是否启用编排模式。

## 一、必备能力判定

| 能力 | 判定标准 | 缺失时的降级 |
|---|---|---|
| 派子智能体 | 存在可派发一次性子任务、并回收最终结果的工具 | 改为串行执行：编排者自己按泳道逐个执行（违反铁律 1，但可交付） |
| 跑命令 | 能执行 shell / 命令行 | 无法自动验证，只能人工验证 |
| 读写文件 | 能创建、修改文件 | 只能产出方案，不能落地代码 |

三项齐备 → 启用并行编排；缺第 1 项 → 串行；缺第 2/3 项 → 停止编排并请用户换平台。

## 二、平台映射表

| 能力 | WorkBuddy | Claude Code | DeepSeek Harness（DSH） |
|---|---|---|---|
| 技能目录（用户级） | `~/.workbuddy/skills/<name>/SKILL.md` | `~/.claude/skills/<name>/SKILL.md` | `~/.dsh/skills/<name>/SKILL.md`（或 `$DSH_HOME/skills/`） |
| 技能目录（项目级） | `.workbuddy/skills/` | `.claude/skills/` | `.dsh/skills/`、`.agents/skills/` |
| 技能加载 | 描述匹配后加载；用户可 `/name` | 同左 | `skill` 工具按**准确名称**加载；用户可 `/name` 直接注入 |
| frontmatter 合法键 | name / description（其余忽略） | name / description（其余忽略） | name / description / whenToUse / disable-model-invocation / user-invocable / metadata（**未知键可能导致整条技能被跳过**） |
| 派发一次性子任务 | `Agent`（subagent_type=general-purpose） | `Task` 工具 | `subagent`（独立上下文）/ `subagent_fork`（继承当前上下文） |
| 子任务续跑/中断 | `SendMessage` / `TaskStop` / `TaskOutput` | 同会话 follow-up | `send_message` / `list_agents` / `wait_agent`（以当前会话实际暴露的工具为准） |
| 整批并行 | 多个后台 Agent + TaskOutput | 多个 Task 并行 | 同一条消息内并发调用多个 `subagent` / `subagent_fork`（并发上限以运行环境为准） |
| 任务结果回收 | 子智能体最终消息（≤30 行 summary） | 同左 | 工具返回的最终答案 + 完成通知 |

## 三、适配要点

1. **技能名必须精确**：DSH 用 `skill` 工具按准确名称加载，技能目录名与 frontmatter 的 `name` 要一致，且为 kebab-case。
2. **不要在项目级与用户级留同名两份**：DSH 项目级优先于用户级，留着旧的项目副本会让用户级更新静默失效。
3. **frontmatter 保持最小合法集**：`name` + `description` 必填；自定义键统一塞进 `metadata:`；`when-to-use` 必须写成 `whenToUse`（DSH 认驼峰）。
4. **卡点用平台的人工确认机制**：DSH 用 `ask_user_question` 发起待确认项，或直接结束本轮等用户回复；不要试图用自动轮询绕过。DSH 没有 `/goal pause` 命令，不要引用。
5. **并行度按平台上限收敛**：DSH 子代理并发上限默认 8、深度默认 1；本编排器的波次并行度（一般 ≤5）已在其内。
6. **子智能体继承当前会话的沙箱与审批策略**：需要子智能体写文件时，先确认目标路径在当前策略下可写；否则会以审批或错误呈现（不会静默成功），不要假设子智能体会自动获得更大权限。

## 四、本仓库的部署方式

源仓库 `improvement-ai` 是唯一真源，`install.sh` 负责部署到各平台：

```bash
bash install.sh --target workbuddy   # 默认
bash install.sh --target dsh
bash install.sh --target claude
bash install.sh --target codebuddy
bash install.sh --target trae        # Trae 国内版：~/.trae-cn/skills
bash install.sh --target trae-intl   # Trae 海外版：~/.trae/skills
bash install.sh --target all         # 全部
```

Trae 国内版技能目录为 `~/.trae-cn/skills`，海外版为 `~/.trae/skills`。Trae 当前仅纳入技能部署；它的子智能体派发与并行能力尚未实测，正式启用编排前先按本文「必备能力判定」探测，缺项按降级表处理。

部署走 bash 重定向（明文通道）写出，写完逐文件复验 `tr -dc '\0' | wc -c` 为 0 —— 见 `env-constraints.md`。
