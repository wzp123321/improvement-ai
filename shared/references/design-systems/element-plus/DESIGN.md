# Element Plus 设计系统（Element Plus + Element Plus X）

> 本文是技能库所有页面原型与前端实现的设计语言基线。**值源是 Element Plus 主题**：项目里的 `--el-*` 运行时变量和项目对其的覆盖值，本文件不复制色值快照。
> 官方依据：[Element Plus Design](https://element-plus.org/en-US/guide/design)（Consistency / Feedback / Efficiency / Controllability）、[Theming](https://element-plus.org/en-US/guide/theming)、[Element Plus X](https://element-plus-x.com/zh/introduce.html)。
> 组件 API 一律按项目实际安装版本核实，方法见 `skills/ts-components`。

## 1. 观感定位

面向结构化的企业中后台与数据运营工作台：**秩序、克制、数据感、低装饰**。页面像一张能让人高效填数据、查数据的工作台，而不是演示页或营销落地页。

- 背景与表面用 Element Plus 的页面底、容器底与轻描边区分，不靠大色块和重阴影。
- 视觉锚点是 Element Plus 的 primary：只给主操作、选中态、链接和关键数据；语义色只表达状态。
- 信息密度偏高，层级靠字重、位置、间距和组件自身的标题/表头拉开，不靠颜色堆叠。
- 每屏主按钮尽量只有一个；其余操作用默认或次要按钮。
- 遵循 Element Plus 的四条设计纪律：一致、反馈、效率、可控。

## 2. 值源与 token

- **唯一值源**：项目实际生效的 Element Plus 主题。需要颜色、字号、圆角、阴影时用 `--el-*` 运行时变量或组件公开的 props/slots；**不写裸 hex、不新建第二套 `--xx-*` token、不复制 tokens 快照**。
- 项目通过 `:root`、主题 class 或 SCSS 覆盖主题时，**以项目覆盖后的值为准**；不吞掉项目主题另起一套。
- 常用语义变量（按需使用，不在此穷举）：

```css
/* 品牌与状态 */
--el-color-primary
--el-color-success / --el-color-warning / --el-color-danger / --el-color-info
/* 文字 */
--el-text-color-primary / --el-text-color-regular
--el-text-color-secondary / --el-text-color-placeholder / --el-text-color-disabled
/* 表面与边框 */
--el-bg-color / --el-bg-color-page / --el-bg-color-overlay
--el-border-color / --el-border-color-light / --el-border-color-lighter
--el-border-radius-base / --el-border-radius-small
```

- Element Plus 的颜色、字号、圆角默认值见其文档与主题源码；**不要凭记忆写变量名**，不确定时查项目样式、已安装主题或官方文档。
- 间距没有一套覆盖全页的官方 token：页面级布局遵循 **4px 基数**的档位（4 / 8 / 12 / 16 / 24 / 32…），并优先沿用项目已有的间距变量或页面壳留白；不要写 13px、18px 这类随机值。

## 3. 页面语法

### 3.1 应用壳不由页面重建
顶栏、左侧导航、多页签（如 `数据资源组 / 数据填报 / 数据集`）是现有应用壳，由项目框架提供。页面只填**内容区**，不重新画侧栏、不画全局顶栏、不复制页签条。

### 3.2 列表管理页（默认屏型）
以团队提供的常见后台表格页截图为基准：

```text
业务页签（可选，如 填报管理 / 表单管理）
┌─────────────────────────────────────────────────────────────┐
│ 全部填报         [搜索名称] [类型 ▾] [状态 ▾] [新增文件夹] [新增填报] │  ← 单行工具行
├─────────────────────────────────────────────────────────────┤
│ 表头（固定）                                                  │
│ 行……                                                         │  ← 表格主体内部滚动
│ 行……                                                         │
├─────────────────────────────────────────────────────────────┤
│                                       共 37 条  [20条/页] 1 2 > │  ← 右下分页，常驻
└─────────────────────────────────────────────────────────────┘
```

- 业务页签之下是**单行工具行**：左为真实业务区块标题（可省），右并排搜索框、筛选项、次操作与主操作。
- 工具行与表格之间不加 hero、说明卡、装饰容器；不把查询区拆成一张独立大卡片。
- 表格用 `el-table`；**表格占满剩余高度并在内部滚动，表头固定，分页始终可见**。长列表不得把分页顶出屏幕，也不让整页跟着滚动。用 `el-table` 的 `height` 或弹性容器约束实现，不靠魔数。
- 分页放右下角，用 `el-pagination`（总数、每页条数、页码、跳页按项目需要配置）。
- 状态列用 `el-tag` 表达语义色 + 文字；行操作使用文字按钮或链接，危险操作走 `el-button` 的 danger 语义并二次确认。
- 新增 / 编辑走 `el-dialog` + `el-form`；详情可用 `el-drawer` 或 `el-descriptions`。

### 3.3 其它屏型
- **详情页**：页头（业务名 + 标识 + 返回/主操作）→ `el-descriptions` → `el-tabs` 承载明细/关联/附件；默认只读，编辑另走弹窗、抽屉或独立表单页。
- **表单页**：页头 → 分组的 `el-form`（`el-form-item`）→ 底部操作条；字段多可分段或分步，但页面仍只使用一个页面标题区。
- **看板**：页头 → `el-card` + `el-statistic` 指标行 → 表格/列表明细区；图表是唯一允许自建视觉的区域。
- **AI 对话页**：见 §5。
- **AI 嵌入业务页**：保留原屏型，AI 交互放 `el-drawer` / 侧栏 / 弹层。

详细骨架、区域→组件与自检清单见 `skills/ts-frontend-design/references/recipes/`。

## 4. 反 AI 味清单（P0）

1. **禁止装饰性小标题**：不要 eyebrow 小标签、全大写小标题、装饰性 01/02/03 编号、每个区块强加一个 section 标题。页签名称、工具行的真实业务标题、表单标签是功能文案，可以使用；分组优先由组件自带标题/表头/业务语义承担。
2. **一个页面只有一个页面级标题区**。标题/说明/操作以页面头或组件本身承载，不叠多层标题。
3. **禁止模板化视觉套路**：蓝紫渐变 hero、玻璃拟态卡片、满屏同质圆角卡片、左侧彩色边框瓷砖、emoji 当功能图标、无意义装饰 blob/波浪、编造的指标。
4. **图标只用组件库**：`@element-plus/icons-vue` 或组件 `icon` prop/slot。不手写图标 `<svg><path>`；只有图表、画布等自建区域可以自绘，仍用 1.6–1.8px 等线描边 + `currentColor`。
5. **不手改组件外观**：不在 `<style>` 里写颜色、字号、圆角去覆盖 `el-*` 外观；不用 `:deep()` 进组件内部。用 props / slots / `--el-*` 变量，都没有则记为待确认。
6. **示例数据必须标识**：数据未知时写“示例 / 待定”，不编造真实指标或客户。
7. **页面文案写人话**：具体、可操作、主动语态；错误告知发生了什么 + 原因（可知时）+ 怎么办；空态给下一步出口。

## 5. Element Plus X（AI 场景）

`vue-element-plus-x` 提供 AI 对话场景组件（会话列表、消息气泡、输入框、思考链、附件、提示集等），视觉继承 Element Plus 设计体系。

- **只在 AI 场景使用**，不要拿它做普通业务页装饰。
- **AI 对话界面直接参考 Element Plus X 官方对话示例**：会话栏 → 消息气泡列表（思考链内嵌在消息流中）→ 底部输入框。不要另造气泡、输入框或会话列表的样式。
- 项目安装的版本可能不同（例如 v1 的 `Sender` 与 v2 的 `XSender` 命名不同）。组件名、props、events 一律以项目 `package.json`、`node_modules` 类型定义或对应版本官方文档为准。
- AI 嵌入普通业务页时，用 `el-drawer` / 侧栏 / `el-dialog` 承载完整对话，原页面保持自己的屏型配方；不要把整个业务页改造成聊天首页。
- AI 回答中的 Markdown、代码块、思考过程、附件等应使用 Element Plus X 配套组件，不用自写一套渲染器。

## 6. 状态与反馈

- 拉数据区域五态齐全：**loading / empty / error / populated / edge**。`el-skeleton` 或 `v-loading` 做 loading；`el-empty` 做空态；`el-result` 或独立错误区做 error 并可重试。
- **error ≠ empty**：请求失败不能展示成“暂无数据”；空态也要给可行动出口。
- 状态由数据驱动，不能只在模板里写假分支。
- 操作有 loading 防重复；成功/失败用 `ElMessage`；危险操作走 `ElMessageBox.confirm` 且写清后果。
- 取消、返回、重试等用户可控制路径保留（对应 Element Plus 的 Controllability）。

## 7. 样式边界

- `<style>` 只写**页面级布局**（区块排布、自建容器、必要的排版）与自建区域样式；不写颜色、字号、圆角覆盖组件外观，不写 `:deep()`。
- 间距用第 2 节的 4px 档位 / 项目间距变量，不写随机像素值；不写 `!important`。
- 自建区域（图表、画布、大屏）可拥有完整样式，但不得假装成组件库内的一部分，也不得修改组件内部。
- 响应式与可访问性：键盘焦点可见、表单 label 与控件关联、状态不只靠颜色、对比度达标；动效只在有功能意义时使用，处理 `prefers-reduced-motion`。

## 8. 原型

- 原型产物是 Vue 3 + TypeScript 单文件组件（`<script setup lang="ts">`），用真实的 `el-*` / Element Plus X 组件组合。
- 用项目 `node_modules` 构建并**真实渲染、看过截图**；空页、半截页、查询区竖向塌掉都算没通过。
- 原型只落在项目根 `prototype/`，**不写 `src/`**；实现时由 `ts-implement` 按已确认原型晋升进 `src/views/...`。
- 流程、屏型配方与自检见 `skills/ts-frontend-design/SKILL.md` 与 `shared/references/rules/ui-prototype-standard.md`。
