# 原型契约规范（UI Prototype Standard）

> 本规范定义**阶段一 UI 原型**的产出契约：产出形态、结构分析、五态演示、数据接入、样式边界与 `_notes.md` 交接。
>
> **三层定位**（互补；冲突时以契约与设计系统为准）：
>
> | 层 | 文件 | 管什么 |
> |---|---|---|
> | 契约层（本文件） | `references/rules/ui-prototype-standard.md` | 原型**结构**：形态、区域、状态、数据接入、交接格式 |
> | 设计系统层 | `references/design-systems/element-plus/DESIGN.md` | 原型**观感与值源**：`--el-*` 主题、页面语法、反 AI 味、AI 场景边界 |
> | 工艺层 | `references/rules/hifi-craft.md` + `references/assets/open-design/craft/` | **通用工艺**：排版、动效、无障碍、反模板 |
>
> **消费方**：阶段一 UI 子 agent（产出）、阶段二 `ts-design`（读原型落组件级布局）、`ts-design-review`（评审核对）。
>
> **形态**：原型 = **真 Vue 3 + TypeScript 单文件组件（SFC）**，由真实 **Element Plus** 组件（AI 场景用 **Element Plus X**）组合，不再手写近似 HTML + CSS。
> **落位**：原型 `.vue` 住**项目根 `prototype/`**，用项目自己的 `node_modules` 构建渲染；归档只存 `_notes.md` 交接件。

---

## 1. 适用范围与产出形态

**何时适用**：阶段一产出 UI 原型时（有页面场景）；`ts-design` **读取**原型落实组件级布局时；`ts-frontend-design` 作为独立视觉稿入口或工艺引擎被调用时。

**产物形态**：

- **Vue 3 + TypeScript 单文件组件（`.vue`）**，`<script setup lang="ts">`，由真实 `el-*` 组件组合；AI 对话场景用 Element Plus X 的对话组件（**按项目安装版本**，v1 / v2 命名可能不同）。
- **落位：项目根 `prototype/`**（不在 `src/` 下）。运行壳（`index.html` / `main.ts` / `vite.config.ts` / `tsconfig.json`）来自 `references/assets/prototype-sandbox/`，依赖用**项目的** `node_modules`——不新建 `package.json`、不另装一份组件库。
- **可构建、可渲染、可截图**：在项目自己的 dev server 里跑起来并真实渲染；交付前必须**看过截图**。
- 视觉**来自 Element Plus 主题**（`--el-*` 运行时变量与项目覆盖值），不来自页面手写的样式。
- **PNG 可选**（导出 / 缩略，非门禁必需）。

**接入前提（三条，缺一不可）**：

1. **依赖**：项目已安装 `element-plus`；涉及 AI 对话 / AI 嵌入时还需 `vue-element-plus-x`。不得为原型引入第二套 UI 库或自行新增依赖。
2. **引入方式照项目 `src/main.ts`**：整体安装或按需 / 自动导入都按项目现有配置。沙箱默认示例为 `app.use(ElementPlus)` + `import 'element-plus/dist/index.css'`；需要 AI 组件时 `app.use(ElementPlusX)`。语言包、全局指令同样照项目。
3. **组件 API 必须经 `ts-components` 核实**：按项目已安装版本的官方文档或类型定义核实 props / events / slots，**不凭记忆**。禁止照抄别的版本的组件名。

**不写什么**：像素级样式复刻；覆盖组件默认外观的 CSS（见 §7）；任何 `src/` 下的文件；
除 `prototype/` 与 `archive-spec/` 外不在项目里新增文件；`data-ui-role`（§9.2 已废止）。

---

## 2. 结构分析方法（三步，先于动手）

拿到参考图 / 截图 / 已有页面时，**按序走完三步再动手**；任一步信息不足则**提问**，不假设。

| 步 | 步骤 | 要得出什么 | 信息不足时 |
|---|---|---|---|
| 1 | **来源确认** | 输入是参考图 / 已有页面 / 纯文字描述？目标视口？ | 问清来源与目标视口 |
| 2 | **区域划分** | 页面由哪几个功能区组成、区与区的边界与顺序 | 划分不清时回问 |
| 3 | **区域 → 组件** | 每个区对应哪个 Element Plus（或 Element Plus X）组件；组件能否承载该区信息 | 组件选型不确定时走 `ts-components` 核实 |

> **不做「六步视觉分析」**：视口栅格、字号层级、颜色角色由 Element Plus 主题承担；页面再推一套近似值只会制造不一致。删除，不保留。
>
> **仍需「视觉方向」判断的场景**：页面含**组件库覆盖不到的自定义区域**时（图表、画布、时间轴定制、大屏等），该区仍需一句话描述方向，按 `references/rules/hifi-craft.md` 做。

---

## 3. 页面结构与归档命名

### 3.1 页面锚点 S-xx

- 页面**从 PRD 场景脊椎 S-xx 推导**，不新增场景外页面。
- 纯规则 / 无页面场景：**不产出原型**，与前端概设 §3.1 对齐时留空说明。
- 页面清单与前端概设 §3.1 以 S-xx **双向核对**；不一致回 PRD 判定。

### 3.2 落位与命名（唯一口径）

原型有**两个位置**，各司其职，**不是两份副本**：

```text
<项目根>/prototype/                          ← 原型实件（唯一真相，跑得起来的那一份）
    index.html  main.ts  vite.config.ts  tsconfig.json   ← 运行壳，来自 references/assets/prototype-sandbox/
    <页面名>.vue                             ← 页面原型
    <Sxx>_<页面名>.vue                       ← 有 PRD 场景号时带 Sxx 前缀

archive-spec/product/ui-V<MAJOR>.<MINOR>.<PATCH>_I<ITERATION>_<描述≤6字>/
    _notes.md                                ← 交接件（见 §10），**只有这一个文件**
```

**命名铁律**（两处一致）：

- 场景号**下划线 + 两位补零**：`S01`、`S02`……**不是** `S-01`。
- 场景号与页面名之间用**下划线** `_` 连接：`S01_公告列表.vue`。
- 页面名用中文业务名，不加空格、不加连字符。
- **不按状态拆份**：五态由文件内的演示场景切换器逐屏切换（§5.3）。

**两个位置的分工**：

| 位置 | 内容 | 进 git | 生命周期 |
|---|---|---|---|
| `<项目根>/prototype/` | 原型 `.vue` + 运行壳 | **否**（`.gitignore` 加 `prototype/`） | 阶段一产出 → 实现时晋升进 `src/` 后消失 |
| `archive-spec/product/ui-*/` | 仅 `_notes.md` | **是** | 长期保留，承担可追溯性 |

> **为什么不各存一份**：同一份原型存两处必然漂移；跑得起来的那份就是真相，归档里的交接件记录映射、占位与未决问题。

**独立视觉稿（无 PRD / 无 S-xx）**：同样落在 `<项目根>/prototype/` 下，直接用 `<页面名>.vue`，并在 `_notes.md` 的「页面清单」标注「独立视觉稿，无 PRD 场景」。

**一次只住一个迭代**：`prototype/` 是扁平目录；上一迭代未实现又来新迭代时，先处置旧原型（晋升或删除）再放新的。

> ⚠ **全仓库落点与命名必须与本节一致。**
> - 历史文档中的 `S-01-页面名.html`、`.html` 状态拆份、`archive-spec/prototype/`、`archive-spec/visual/` 写法**均作废**。
> - 「归档 `ui-*/` 里放 `.vue`」**作废**——按上表分工。

### 3.3 页面骨架节奏（Element Plus 中后台）

中后台页面有固定节奏，**禁止每页发明布局**。默认列表管理页以团队参考截图为基准：

```text
应用壳（顶栏 / 左侧导航 / 多页签，由项目框架提供）
└─ 业务页签（可选）→ 单行工具行 → 表格（固定表头、内部滚动）→ 分页（右下，常驻）
新增 / 编辑 → el-dialog > el-form；详情 → el-descriptions / el-drawer
```

六类屏型的详细骨架见 `skills/ts-frontend-design/references/recipes/`：`list-page`、`detail-page`、`form-page`、`dashboard`、`ai-chat`、`ai-embed`。

**应用外壳**（Layout / 侧边导航 / 多页签）由项目框架提供，**不写在页面文件里**（`references/rules/vue-standard.md` §3.1）。

---

## 4. CJK 排版纪律

### 4.1 适用范围

本节**只管页面自己写的文本**，不管组件内部文本。组件渲染的标题 / 正文 / 按钮 / 表格单元格，其字号 / 行高 / 字距**由 Element Plus 主题决定**，页面不得再指定。

适用对象：空态文案、`el-result` / `el-empty` 的标题与说明、自建区域文本、`_notes.md` 里页面自带的说明文字。

### 4.2 硬性数值

**行高**

| 文字类型 | 字号 | 行高 | 说明 |
|---|---|---|---|
| 大标题 | ≥32px | **1.3–1.4** | 中文大标题不加负字距 |
| 中标题 | 20–28px | 1.4–1.5 | — |
| 正文 | 14px | **1.7–1.8** | 中后台正文基准 |
| 辅助 / 次要 | 12px | 1.6–1.7 | 次要说明文字 |

**行宽**：正文行宽 **≤ 65ch**；超过则收窄内容容器，不让整页跑满 4K。

**字距**

| 场景 | 字距 |
|---|---|
| 全大写西文 | **0.06–0.1em**（必加） |
| 小字（≤12px） | 0.01–0.02em |
| **中文标题** | **0（禁止负字距）** |
| 中文正文 | 0（默认不调） |

**字重**：三档（400 / 500–550 / 600），很少 700+。**不写档外字号**（如 13px）。

### 4.3 字族

- 默认用项目 Element Plus 主题的字体栈（由主题 / 全局样式提供），页面不写 `font-family` 覆盖。
- 需要展示字体时用项目已有的字族变量或主题配置；不凭记忆造 `--el-*` 字体变量，不自己造 token。
- 字族总数 **≤ 2 + 系统 fallback**；不用 `system-ui` / Inter / Roboto 当展示标题。

---

## 5. 状态覆盖与演示实现

### 5.1 五态契约

凡**拉取 / 接收数据**的区域，五种状态**必须齐全**：

| 状态 | 含义 | 要求 |
|---|---|---|
| `loading` | 请求中 | 用组件内置加载态（`v-loading` / `el-skeleton`）；组件无内置态时才自建，不用无限转圈 |
| `empty` | 请求成功但无数据 | 讲人话 + 给**主操作**入口；区分「从未有数据」与「筛选后无结果」 |
| `error` | 请求失败 | 文案 = 出了什么 + 可知原因 + 能做什么（可重试） |
| `populated` | 有数据 | 默认态 |
| `edge` | 边界数据 | 超长文本截断、单条、万级条数、超长枚举等 |

**铁律**：`error ≠ empty`。两者用不同的视觉与文案，不得互相顶替。

### 5.2 数据接入：数据驱动，不写假分支

- 原型列表 / 数据区的数据必须来自**可真实执行的 mock 请求**（或项目已有的请求 / 数据 hook），不是模板里写死的静态数组 + 假状态分支。
- 原型 mock 的接口形状建议：

```ts
api(params) => Promise<{ rows: T[]; total: number }>
// params = { ...筛选条件, pageNum, pageSize }
```

- 用 `el-table` 展示行：`el-table :data="rows"`；加载 / 空 / 错状态由请求的 pending / reject / 空结果驱动（如 `v-loading` + `#empty` 插槽 + 表格区外的 `el-result`）。
- 分页用 `el-pagination`；筛选、关键字、每页条数变化后回到第 1 页；筛选必须真实生效，空结果由逻辑算出。
- 项目已有 `useTable` 或数据 hook 时优先复用，不绕过它的数据管线；没有时至少用 mock 请求驱动五态与分页。
- **不要**在模板里写死的 `v-if="isError"` 假分支来替代真实状态；状态必须可被 mock 数据 / 请求结果演示。
- 操作成功后刷新真实数据（重新请求），不从界面里偷偷 push 假行。

### 5.3 演示实现

- 页面放一个**演示场景切换器**（一组 `el-button` 或 `el-radio-group`），切换它**改变 mock 接口的返回**（正常 / 延迟不结算 → loading / 空数组 → empty / reject → error / 超长数据 → edge）。
- 切换器与 mock 数据**必须用 `⚠ 演示脚手架` 注释显式标出**，并在 `_notes.md`「待替换占位」逐条列出。
- 切换器同时暴露到 `window.__odScenario`（一行，同样标 `⚠ 演示脚手架`），供无头截图脚本逐屏驱动；实现时一并删。
- 五态必须在**同一交付内可逐屏看到**，不能只交正常态。

### 5.4 交互控件的状态

控件状态（`hover` / `focus-visible` / `active` / `disabled` / `loading`）**由 Element Plus 提供**，页面不自建。页面只需保证语义正确：

- 状态机不允许的动作**不做入口**（不出现“点了才报错”的按钮）。
- 批量操作未选中时**禁用**。
- 危险操作独立 `danger` 语义 + 二次确认，不用主色顶替。

### 5.5 动效纪律

- **组件内部动效由组件库决定**，页面不得覆盖其曲线与时长。
- 页面自建区域（自定义图表、自绘容器）的动效：曲线 `cubic-bezier(0.2,0,0,1)`；时长 即时 50–100 / 状态确认 150 / 进入 200–300 / 跨屏 300–500ms。
- 自建动效默认处理 `prefers-reduced-motion`：关闭轴向运动，淡入淡出可保留。

---

## 6. 运行与验证

原型验证方式是**在项目里把它跑起来**。

**准备沙箱**：

1. 把 `references/assets/prototype-sandbox/` 的文件拷到 `<项目根>/prototype/`。
2. `main.ts` 的组件库与主题引入方式**照项目 `src/main.ts` 抄**（整体 / 按需导入、`--el-*` 主题覆盖、语言包、全局指令都照它）。
3. `main.ts` 的 `import Prototype from './Sxx_页面名.vue'` 指向当前原型。
4. 项目 `.gitignore` 加一行 `prototype/`。
5. **不新增依赖、不新建 `package.json`**：`vite` / `@vitejs/plugin-vue` / `vue` / Element Plus / Element Plus X 全部从项目 `node_modules` 解析。

**怎么跑**：

```bash
cd prototype
npx vite                 # 起 dev server，看渲染
npx vite build           # 一次构建检查
```

**交付前必须做到**：

- **构建通过**：`vite build` 无报错。
- **真实渲染过并看过截图**——空白页 / 半截页面即不算通过。
- **五态逐屏验证**：用 §5.3 的切换器逐屏过一遍，确认五态都能看到且文案正确。
- **列表页核对**：表头固定、表格主体内部滚动、分页始终可见（见列表页配方）。
- **依赖写进 `_notes.md`**：Element Plus 版本；如果用了 Element Plus X，记录版本以及组件名（v1 / v2 命名不同）。
- **确认对项目零影响**：`prototype/` 是独立入口，默认不进生产构建、不进项目 `tsconfig` 的 `include`；项目若自定义多入口构建或全仓库 `include`，把 `prototype/` 排除，排查结论写进 `_notes.md`「待替换占位」。

> `_notes.md` 的截图与临时中间产物**均不得进 git**；`prototype/` 本身也不进 git（§3.2）。

**无头截图与原型注意点**：见 `references/assets/prototype-sandbox/README.md`。

---

## 7. 值源与样式边界

### 7.1 值源

- **颜色 / 字号 / 圆角 / 阴影的唯一值源 = Element Plus 主题**（运行时由 `--el-*` 变量提供；项目若覆盖主题，以覆盖后的值为准）。
- 页面需要主题变量时，直接用**运行时语义变量名**（`--el-color-*` / `--el-text-color-*` / `--el-bg-color-*` / `--el-border-color-*` 等）。
- **禁止**：自定义 `--p-*` 前缀变量；把主题快照抄进 `:root`；在页面里重建一套视觉值；写裸 hex 色值覆盖组件。
- 间距没有全页级官方 token：页面级间距按 **4px 基数**档位（4 / 8 / 12 / 16 / 24 / 32…）或项目已有间距变量，**不写随机 px**。

### 7.2 样式边界（红线 #3 的原型侧表述）

**默认样式不需要覆盖。不在 `<style>` 里写额外 CSS。**

允许写的样式**只有页面级布局**：

| 允许 | 例 |
|---|---|
| 页面区块的纵向 / 横向排布 | `.page { display:flex; flex-direction:column; gap:16px }` |
| 页面自己插入的容器的排布 | 工具行右侧控件容器 `.toolbar-right { display:flex; flex-wrap:wrap; gap:8px }` |
| 页面自建区域的全部样式 | 自绘图表容器等 |

不允许：

| 不允许 | 为什么 |
|---|---|
| 改组件的颜色 / 字号 / 行高 / 圆角 / 内边距 | 覆盖组件默认外观，与主题脱节 |
| 用 `:deep()` 进组件内部 | 耦合组件私有结构，组件升级即坏 |
| 复制组件库 CSS 再改 | 同上，且必然漂移 |

**自检**：如果 `<style>` 里出现色值、字号、圆角，先问「这是页面级布局吗」——不是就删掉。正例反例见 §9.3。

- 反 AI 味 P0（蓝紫强调色、双色渐变、emoji 当图标、编造指标、lorem、装饰性小标题）见 `references/rules/hifi-craft.md` §5。

---

## 8. 交互与权限显隐

- 按钮**显隐 / 禁用**必须与后端概设**权限矩阵**一致。
- 状态机**不允许的动作不做入口**（不出现“点了才报错”的按钮）。
- 危险操作独立 `danger` 语义 + **二次确认**，不用主色顶替“危险”。
- 二次确认的**文案写明后果**，不写「确定吗？」。
- 文案：按钮 = 动词 + 对象；全站同动作同词；UI 中文业务词；**emoji 不作功能图标**。

---

## 9. 区域 → 组件映射

### 9.1 映射就在模板里

真组件形态下区域**就是**组件本身，映射在模板里直接可见：

```vue
<el-tabs v-if="hasTabs" v-model="activeTab">…</el-tabs>
<div class="toolbar">
  <span class="toolbar-title">全部填报</span>
  <div class="toolbar-right">
    <el-input v-model="keyword" placeholder="搜索填报名称" clearable />
    <el-select v-model="type" placeholder="全部填报类型">…</el-select>
    <el-button>新增文件夹</el-button>
    <el-button type="primary">新增填报</el-button>
  </div>
</div>
<el-table :data="rows" height="100%">
  <el-table-column prop="name" label="填报名称" min-width="220" show-overflow-tooltip />
  <el-table-column prop="status" label="填报状态">
    <template #default="{ row }"><el-tag :type="row.statusType">{{ row.status }}</el-tag></template>
  </el-table-column>
</el-table>
<el-pagination v-model:current-page="page" :total="total" />
```

读这段代码就知道：页签是 `el-tabs`，搜索是 `el-input`，表格是 `el-table`，状态是 `el-tag`，分页是 `el-pagination`。**比角色词更精确，且不会说谎**。

### 9.2 `data-ui-role` 词表：废止

**随真组件形态废止。** 原词表（角色词 + 封闭词表）不再适用，新原型**不写** `data-ui-role`。

废止理由：该词表是为无组件身份的 HTML 原型设计的替身锚点；真组件形态下它成了**第二套真相**。历史归档 HTML 稿保留原样，不要照抄进新的 SFC 稿。

### 9.3 正例与反例（§7.2 的白名单判定）

```css
/* ✅ 允许：页面区块纵向排布 */
.list-page { display: flex; flex-direction: column; gap: 16px; }

/* ✅ 允许：页面自己插入的容器排布 */
.toolbar { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
.toolbar-right { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; }

/* ❌ 不允许：改组件外观（改 el-tag 的颜色） */
.el-tag { --el-tag-bg-color: #e8f5e9; }

/* ❌ 不允许：用 :deep 进组件内部改结构 */
.list-page :deep(.el-table__body) { display: block; }
```

> 页面级布局容器的 px 值按 §7.1 的 4px 档位；不要在容器里写颜色 / 字号 / 圆角。

---

## 10. `_notes.md` 契约

每个原型归档目录**必须**附一份 `_notes.md`，作为**原型 → 阶段二**的交接件。最少包含：

| 小节 | 内容 |
|---|---|
| **页面清单** | 每个原型 `.vue` 的**沙箱路径**（`<项目根>/prototype/Sxx_页面名.vue`）、对应 S-xx 与页面名；是否为独立视觉稿；五态切换方式 |
| **区域 → 组件映射** | 逐区列出：区域名 / 实际使用的 Element Plus（或 Element Plus X）组件 / 该区承载的关键信息 / 具名槽名 |
| **token 使用** | 用到的 `--el-*` 变量及用途；项目主题覆盖说明 |
| **待替换占位** | mock 接口、演示脚手架、硬编码数据、临时回调，逐条列出 |
| **未决问题** | 需要阶段二确认的选型、映射多解、口径分歧；**以及本次实测发现的组件库坑** |

> `_notes.md` 是**给实现者的**，不是给评审者的总结。写得像交接单，不像报告。
>
> 实测发现（未进 `.d.ts` 但运行时生效的 API、文档缺失的组件、隐藏前置条件等）是团队最有价值的反馈来源。

---

## 11. 交稿自检清单

产出后**逐项勾选**，全过才归档：

**契约（本文件）**

- [ ] 产物是 `.vue`（Vue 3 + TS，`<script setup lang="ts">`），由真实 `el-*` 组件组合；AI 场景用 Element Plus X
- [ ] 原型落在 `<项目根>/prototype/`，命名符合 §3.2（`[Sxx_]<页面名>.vue`，下划线、两位补零）
- [ ] `archive-spec/product/ui-*/_notes.md` 已写，含 §10 五个小节，且「页面清单」登记了每个原型的沙箱路径
- [ ] 运行壳来自 `references/assets/prototype-sandbox/`，依赖用项目的 `node_modules`（**未新增依赖、未新建 `package.json`**）
- [ ] 项目 `.gitignore` 已含 `prototype/`
- [ ] 数据来自可执行 mock 请求或项目已有数据 hook，筛选 / 分页真实生效，未用写死静态数据 + 假状态分支
- [ ] 组件 API 经 `ts-components` 按安装版本核实，未凭记忆写 Props；未照抄不匹配版本的组件名
- [ ] 五态齐全且**可逐屏演示**；`error ≠ empty`
- [ ] **`<style>` 中只有页面级布局**，无颜色 / 字号 / 圆角，无 `:deep()`（§7.2）
- [ ] 列表页：表头固定、表格主体内部滚动、分页始终可见；工具行为单行紧凑布局（参考截图）
- [ ] 按钮显隐 / 禁用与后端概设权限矩阵一致；无状态机外动作入口
- [ ] 页面自写文本符合 §4 的 CJK 数值
- [ ] **在项目沙箱里构建过（`vite build`）并看过渲染截图**（§6）
- [ ] 已确认对项目构建 / 类型检查 / lint 零影响（或已排除 `prototype/`，结论记进 `_notes.md`）
- [ ] 未写任何 `src/` 文件；未写 `data-ui-role`

**工艺（`references/rules/hifi-craft.md` §7）**

- [ ] 屏型配方被遵循；无装饰性小标题 / eyebrow / 编号
- [ ] 视觉方向单一、可描述（自建区域）；无 AI 默认蓝紫 / 渐变 / 瓷砖 / 玻璃卡片
- [ ] 无 emoji 功能图标、无 lorem、无编造指标
- [ ] 页面自建区域的处理：`prefers-reduced-motion` 生效

**增强（可选，检测到 OD daemon 时）**

- [ ] `od lint` 通过 —— ⚠ **SFC 形态下暂不适用**，见 §12。

---

## 12. 增强层：OD headless 能力（可选）

> **定位**：**增强，非依赖**。下游用户项目不具备 OD daemon 环境；本节能力不可用时**必须退化**为 §11 的人工清单，产出流程**不得中断、不得报错**。

### 12.1 能力检测

探测本机 OD daemon 端口是否可达；可达则启用 §12.2 / §12.3，不可达跳过并走 §11 人工清单。

### 12.2 P0 反 AI 味门禁 —— ⚠ SFC 形态下暂不可用

原命令针对 HTML 文件（`od lint <原型>.html --fail-on p0`）。**SFC 不是 HTML，该命令不再直接适用**；且其判据主要针对手写 CSS——真组件形态下这类问题多来自自建区域，覆盖面已缩小。**处置**：暂以 §11 的人工清单替代。

### 12.3 PNG 导出（可选产物）

`od export` 入参为 HTML，SFC 需先构建；**非门禁必需**。验证截图目前由 §6 的项目沙箱承担。

### 12.4 端口铁律

若检测 OD daemon：**必须显式传 `--daemon-url`**，daemon 端口动态分配，禁止假定固定端口。
