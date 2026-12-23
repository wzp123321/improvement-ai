# 代码生成规范（Element Plus / Element Plus X）

> 动手前先按 `SKILL.md` 第 1–2 步确认项目安装版本与组件真实 API。本文件是红线，不是 API 手册。

## 1. 禁止手写图标 path

不自行编写**图标**的 `<svg>`、`<path>`。图标需求用 `@element-plus/icons-vue` 图标组件，或组件的 `icon` prop / slot，图标名从已安装版本导出中确认。

> **例外：自建区域**。组件库未覆盖的图表、画布、时间轴定制等自建区域可以自绘 SVG，按 `references/rules/hifi-craft.md` 的等线 1.6–1.8px 描边 + `currentColor`。**图标仍然一律走 Element Plus 图标**，自绘通道不适用于图标。

```vue
<!-- ❌ 手写图标 path -->
<el-button><svg><path d="M18 8A6..." /></svg></el-button>

<!-- ✅ 用图标组件 -->
<el-button :icon="Search">搜索</el-button>
```

## 2. 修饰词通过 props 表达，不做自定义 UI

用户口语里的修饰词通常是 props 语义，不是让你另画一套外观：

| 用户说法 | 含义 | 实现 |
|---|---|---|
| “告警按钮” | 告警样式按钮 | `<el-button type="warning">` |
| “成功提示” | 成功状态提示 | `<el-alert type="success">` |
| “主要按钮 / 主按钮” | 主要操作 | `<el-button type="primary">` |
| “危险操作” | 危险样式 | `<el-button type="danger">` |
| “加载中” | 加载状态 | `loading` prop |
| “禁用 / 不可用” | 禁用状态 | `disabled` prop |
| “圆角” | 圆角样式 | `round` 等组件公开的 prop |

先查类型定义 / 官方文档确认该 prop 存在再用；不存在时**不要硬写 CSS 冒充**，记录为待确认或找公开 slot。

## 3. 默认样式不需要覆盖

用户没有明确要求特定颜色、尺寸、间距、圆角时，使用组件默认样式，不在 `<style>` 里写额外 CSS。

```vue
<!-- ❌ 覆盖组件外观 -->
<el-button class="custom-btn" type="warning">告警</el-button>
<style>
.custom-btn { color: #fff; background: #e6a23c; }
</style>

<!-- ✅ 用 props -->
<el-button type="warning">告警</el-button>
```

`el-button type="warning"` 已自带告警配色。页面自写样式只做页面级布局，不写颜色 / 字号 / 圆角，不用 `:deep()`。

## 4. 官方示例优先

- Element Plus：对应版本的组件文档示例是代码起点。
- Element Plus X：**直接参考官方对话示例**的组合与默认交互；不要另造气泡、输入框、会话栏样式。版本不同组件名可能不同（v1 `Sender` / v2 `XSender`），以项目安装版本为准。
- 示例里的行内 `style`（例如 flex 高度约束）只作布局参考；不把它复制成满页行内样式，优先放 `<style scoped>` 的页面级布局类。

## 5. 不编造不存在的 Props

想改组件外观或行为，先核实是否有对应 prop / slot：

| 想要的效果 | 先查 | 没有就别写 |
|---|---|---|
| 改变尺寸 | `size` | ✗ 不硬编码 width / height |
| 圆角 | `round` / `circle` 等 | ✗ 不硬编码 border-radius |
| 改变颜色 | `type` / `color` 等 | ✗ 不硬编码 color / background |
| 朴素风格 | `plain` | ✗ 不手写浅色样式 |
| 文字按钮 | `text` / `link` | ✗ 不把普通按钮用 CSS 扒光 |

## 6. 代码形态

- 使用 `<script setup lang="ts">`，Props / Emits / Expose 带类型。
- 引入方式与项目一致：整体安装 `ElementPlus` 还是按需 / 自动导入，看项目 `main.ts` 与构建配置；不另挑一套。
- 需要主题变量时用 `--el-*` 运行时变量；不写 `:root` 里的自有 token，不复制 tokens 快照。
- 数据区状态齐全：loading / empty / error / populated / edge；error ≠ empty，状态由数据驱动。
