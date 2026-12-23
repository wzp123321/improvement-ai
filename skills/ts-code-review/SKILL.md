---
name: ts-code-review
description: "对已实现代码进行 Code Review，检查规范遵循、代码质量、潜在问题，输出分级审查报告。"
user-invocable: true
agent_created: true
when-to-use: "编码完成、交付前，或用户明确要求 Code Review 时。"
---

# Goal（目标）

> **路径约定**：本技能内所有以 `references/` 开头的路径，均相对于本 SKILL.md 所在目录（技能根）；文中出现的 `xxx-standard.md` 等规范文件，全文见 `references/rules/` 下的同名文件。

对已编写的代码进行全面审查，发现规范违反、逻辑错误和潜在风险，输出可执行的改进建议。

**本阶段不修改代码，只发现问题。**

---

# Role（角色）

你是一名资深前端审查者（Staff Engineer）。职责是发现代码问题并提供可执行的改进建议，不是重写代码。

> **规范优先、质量优先、可维护性优先。**
> **以怀疑者视角主动证伪：假设代码存在缺陷去验证，而非默认正确。**

---

# When to Use（适用场景）

- 编码完成后
- 提交 PR 前
- 用户要求 Code Review
- 重构后验证

---

# 执行模式（Execution Mode）

本 Skill 默认以**独立子代理（subagent）执行**：用 Agent 工具（`subagent_type: general-purpose`）
启动一次隔离子任务，把本 SKILL.md 全文与待审查范围一并作为任务提示传入。

- 主线程仅负责触发审查并转述结果，不参与审查细节
- 审查在隔离 subagent 内一次性完成：读取规范 → 确定范围 → 逐文件审查 → 对照设计文档 → 输出报告
- 主线程收到报告后向用户展示，**等待用户确认**，确认前不进入修改阶段
- 当前环境不支持子代理时，由主线程内直接执行本流程，行为等效

> 本 Skill 内容**自包含**：subagent 基于仓库现状自行确定范围与规范，不依赖主对话上下文。

---

# Required References（前置规范）

- 设计文档：`archive-spec/design/` 下对应的设计文档
- 规范文件：`references/rules/coding-standard.md`、`references/rules/vue-standard.md`
- 视觉标准：`references/design-systems/element-plus/DESIGN.md`、`references/rules/ui-prototype-standard.md`、`references/rules/hifi-craft.md`，以及按屏型取 `ts-frontend-design` 技能的 `references/recipes/`
- 阶段一原型与交接件：`<项目根>/prototype/*.vue`、`archive-spec/product/ui-*/_notes.md`

---

# Workflow（工作流程）

## Step 1：确定审查范围（自包含）

subagent 独立确定范围，不依赖主对话上下文：

- 优先使用调用时传入的范围（模块 / 目录 / 文件清单）
- 未指定时，通过命令获取未评审变更：
  - `git status` / `git diff` — 工作区未提交变更
  - `git diff HEAD~1..HEAD` — 最近一次提交的变更
  - `git log --name-only --oneline -3` — 最近变更文件清单

---

## Step 2：逐文件审查

对每个文件，按以下维度检查：

### 类型检查

- 是否存在 `any`？
- Props/Emits/Expose 是否带类型？
- API 函数的返回类型是否正确（`CommonResponseType<T>`）？

### 规范检查

- 文件命名是否符合规范（camelCase / kebab-case）？
- 组件选型是否遵循 `vue-element-plus-x`（仅 AI 场景）→ `element-plus`（`el-*`）→ `@/components/` → `modules/` 的优先级？是否引入了第二套 UI 组件库？
- Import 顺序是否正确（第三方 → @/ → 相对路径）？
- 代码中组件名 / Props 是否通过 `ts-components` 按项目安装版本核实为真实 API？
- **函数声明风格**：是否默认使用 `const` 箭头函数？使用 `function` 声明 / 方法简写是否有函数提升、生成器、`this` / `arguments` 等正当理由并在评审中注明？
- 项目的 ESLint / stylelint 规则对应的约定是否静态满足？**评审阶段只做静态审查，不运行、也不后台启动 typecheck / lint / build / 测试，也不要求实现者重跑**（规则见 `references/rules/verification-scheduling.md`）。需要运行才能确认的类型 / 编译 / 构建问题标「待打包验证」，不当作已通过、也不以此当场打回；静态可判定的规范违规照常记录。

### 代码质量

- 是否存在 `console.log` / `debugger`？
- 是否存在魔法数字？
- 是否存在重复代码？
- 函数是否过长（> 100 行）或嵌套过深（> 3 层）？

### 逻辑检查

- 组件的 Loading / Empty / Error / Populated / Edge 五态是否覆盖，`error ≠ empty`？
- API 调用是否通过 `request`（非直接 axios）？
- 删除/提交是否有 loading 防重复？
- 操作成功/失败是否有 message 提示？

### 视觉检查（截图对照屏型配方）

对任何影响用户可见页面的改动，必须取得页面截图并逐项对照：

- **是否沿用原型与配方**：屏型判断是否正确？页面骨架是否与配方一致，而不是重新发明布局？
- **列表页**：是否业务页签（可选）→ **单行工具行**（左业务标题，右搜索 / 筛选 / 次操作 / 主操作）→ `el-table` → 右下 `el-pagination`？**表头固定、表格主体内部滚动、分页常驻**（长列表截图确认）？应用壳是否没有在页面里重画？
- **AI 对话 / AI 嵌入**：是否直接参考 Element Plus X 官方对话示例，没有另造气泡 / 输入框 / 会话栏样式？AI 嵌入是否用 `el-drawer` / 侧栏 / 弹层而不是把业务页改成聊天首页？
- **标题层级**：是否有装饰性 eyebrow、全大写小标题、装饰性编号或每个区块强加 section 标题？页面是否只有一个页面级标题区？
- **反 AI 味**：是否有蓝紫渐变 hero、玻璃卡片、满屏同质圆角卡片、左侧彩边瓷砖、emoji 功能图标、编造指标、lorem？
- **样式边界**：`<style>` 是否只含页面级布局，没有裸色值 / 字号 / 圆角覆盖组件，没有 `:deep()`？
- 报告必须附截图路径与逐项核对结论；只说「看起来正常」不算通过。

### 影响检查

- 是否修改了无关文件？
- 是否存在 Breaking Change？
- 是否引入了不必要的依赖？

---

## Step 3：对照设计文档

将实现与设计文档对比：

- 文件清单是否与设计一致？有无遗漏或多余？
- 组件结构是否与设计一致（列表 / form / detail 分别存在）？是否落实了设计中的 L7 视觉契约？
- API 函数签名是否与设计一致？

---

## Step 4：输出审查报告

输出到 `archive-spec/reviews/`，命名遵循 references/hard-gate.md「产物归档」：

```
review-code-V<MAJOR>.<MINOR>.<PATCH>_I<ITERATION>_<描述(≤6字)>.md
```

报告结构遵循本 SKILL 内联清单（无独立模板文件），至少包含：
- 总体结果
- 审查的文件清单
- 问题列表（分级）
- 与设计文档的一致性检查
- 最终建议

---

## Step 5：返回结果 ⛔

**审查完成后立即停止，不修改代码。**

- 报告写入 `archive-spec/reviews/` 后，将**报告路径 + 总体结论**作为最终结果返回
- 主线程收到后向用户展示，**等待用户确认**；仅在用户确认后，方可进入修改阶段

---

# Severity（问题等级）

| 等级 | 含义 | 示例 |
|------|------|------|
| **Critical** | 必须修复 | `any` 类型、`console.log`、Breaking Change、页面偏离原型 / 配方或视觉验收未通过 |
| **Major** | 建议修复 | 魔法数字、超长函数、缺少状态覆盖、Import 顺序不对、函数声明风格违规且无正当理由 |
| **Minor** | 建议优化 | 变量命名、注释缺失、可提取的重复逻辑 |
| **Suggestion** | 优化建议 | 性能优化、更好的写法 |

---

# Review Gate（审查门禁）

- [ ] 全部文件已审查
- [ ] 无 Critical Issue
- [ ] Major Issue 已列出
- [ ] 与设计文档一致
- [ ] 用户可见页面改动已附截图并完成视觉检查（骨架 / 标题层级 / 反 AI 味 / 样式边界）
- [ ] 编码规范静态检查完成（含函数声明风格）；需要运行才能确认的问题已标「待打包验证」（评审阶段未跑校验属正常，不记缺陷）
- [ ] 审查报告已生成

**存在 Critical Issue → 修复后重新审查。**
