---
name: ts-components
description: >
  当任务涉及 Element Plus 或 Element Plus X 组件时触发：代码中 import 'element-plus' 或 'vue-element-plus-x'、
  使用 el-* 组件或 Element Plus X 对话组件、或需要核实组件 API 时。不触发：与组件使用无关的讨论。
user-invocable: true
agent_created: true
when-to-use: "任务涉及 Element Plus（el-*）或 Element Plus X（vue-element-plus-x）组件：选择组件、核实 props/events/slots、生成或评审组件代码时。"
---

# Element Plus / Element Plus X 组件核实

> **路径约定**：本技能内以 `references/` 开头的路径，均相对于本 SKILL.md 所在目录。
> **工具范围**：本技能用于查询组件真实 API 与生成组件代码。查文档、读已安装类型定义、读项目已有用法都可以；**不得凭记忆编造组件 API**，也不要为了查组件去大改业务代码。

## 第零步：加载代码生成规范

在编写或评审任何组件代码之前，先读取：

```
references/code-generation.md
```

该文件包含代码生成红线，必须遵守。

## 第 1 步：确认项目安装的版本

先读项目 `package.json` / lockfile，确认 `element-plus` 与 `vue-element-plus-x` 是否存在及版本；不在项目根时先定位实际安装位置。例如：

```bash
node -p "require('element-plus/package.json').version"
node -p "require('vue-element-plus-x/package.json').version"
```

版本很重要：Element Plus X v1 与 v2 的组件名不同（例如输入组件在 v1 叫 `Sender`，v2 改为 `XSender`），不要照抄别的版本的示例。

## 第 2 步：从与版本一致的来源核实 API

按以下优先级取证，**每个要使用的组件在动手前至少核实一次**：

1. **项目已有封装/用法**：先看 `src/components/` 与同模块页面如何用该组件。项目封装是最终口径。
2. **已安装包的类型定义**：在 `node_modules/element-plus/es/components/<组件>/` 与 `node_modules/vue-element-plus-x/` 下查 `.d.ts` / 导出，确认 props、events、slots、组件名。
3. **与安装版本一致的官方文档**：
   - Element Plus：<https://element-plus.org/>（组件页、Design、Theming）
   - Element Plus X：<https://element-plus-x.com/>；v2 在 <https://v2.element-plus-x.com/>
4. **官方示例**：Element Plus 组件文档中的示例、Element Plus X 对话示例是代码起点；示例里的行内 `style` 只作布局参考，不要原样扩散到业务页面。

**无法核实**（包未安装、类型找不到、文档不可达）→ 停下，把缺口写进「待确认项」，不要猜一个看起来像的 prop 或组件名。

## 第 3 步：按规范生成/评审代码

- Vue 3 + TypeScript，`<script setup lang="ts">`，Composition API。
- Element Plus 组件用 `el-*`（`<el-button>`、`<el-table>`、`<el-dialog>` …），图标用 `@element-plus/icons-vue` 或组件 `icon` prop / slot。
- **Element Plus X 只用于 AI 场景**（对话、消息、输入、思考链等）；组合方式直接参考官方对话示例。普通业务页不拿气泡、Sender 等做装饰。
- 遵循项目现有引入方式：`main.ts` 若整体安装 `ElementPlus` 就照它；若用按需引入 / 自动导入就照项目配置，不另挑一套。
- 组件 props 的值必须在核实到的合法范围内；不要为“看起来更好看”覆盖组件默认样式。
- 完整代码包含 `<template>`、`<script setup lang="ts">`，需要时再写 `<style scoped>`（只允许页面级布局）。
- 设计值用 `--el-*` 运行时变量或组件 props，不写裸 hex、不新建第二套 token。

## 何时使用哪个组件

- **Element Plus X 是 AI 场景组件库**：会话列表、消息气泡（`Bubble` / `BubbleList`）、输入框（`Sender` / `XSender`）、思考链（`Thinking` / `ThoughtChain`）、附件（`Attachments`）、欢迎语 / 提示集（`Welcome` / `Prompts`）等。版本不同，组件名以实际安装为准。
- 普通中后台页面：先用 Element Plus 的表单、表格、分页、弹窗、抽屉、描述列表、标签等；需要项目封装时优先 `src/components/` 已有组件。
- 不确定某个说法对应哪个组件时，先按语义查官方组件列表或类型导出，再向用户确认；不要拿一个近似组件硬套。

## 关键规则

1. **先核实，再使用** — 组件名、props、events、slots 必须来自与安装版本一致的来源。
2. **项目封装优先** — 已有 `src/components/` 封装先看它的用法与限制。
3. **官方示例优先** — 先参考对应版本的示例，再按项目场景最小改动。
4. **语义用 props** — “告警按钮”“成功提示”“加载中”是 `type` / `loading` 等 props，不手写一套样式。
5. **默认样式不覆盖** — 不改组件内部的颜色、字号、圆角；需要主题差异用 `--el-*` 或项目主题。
6. **AI 组件只在 AI 场景** — Element Plus X 的对话组件不用于普通业务页装饰。
7. **API 为空不编造** — 查不到或不支持就如实说明并记录待确认项。
8. **组件来源唯一** — 组件选择以项目实际依赖（Element Plus / Element Plus X / `src/components`）为准，不引入第二个 UI 库。
