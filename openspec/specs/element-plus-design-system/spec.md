# element-plus-design-system Specification

## Purpose

让多智能体生成的前端页面统一遵循 Element Plus 设计语言与固定页面语法，以组件库主题为唯一视觉值源，而不是让每个页面各自发挥。同时为 AI 场景给出明确、受限的组件组合方式，消除 Te 私有组件库残留。

## Requirements

### Requirement: Element Plus 是唯一设计底座
前端技能、规则、模板与运行壳 SHALL 以 Element Plus 组件和 `--el-*` 主题变量为唯一视觉值源；SHALL NOT 要求或引用 `te-*` 组件、`@tiansu/*` 包、`tsweb` 命令或 `tiansu-web` 设计系统。

#### Scenario: 加载前端技能
- **WHEN** 智能体加载任一前端设计或实现技能
- **THEN** 其中不出现任何 Te 专属组件、包名、CLI 或设计系统要求

#### Scenario: 页面需要主题色
- **WHEN** 页面需要颜色、字号、圆角或间距
- **THEN** 使用 Element Plus 主题变量或项目对其的覆盖值，不硬编码裸色值、不另建第二套 token

### Requirement: Element Plus X 仅用于 AI 场景
AI 对话与智能交互组件 SHALL 仅在 AI 场景中使用：独立对话页用会话栏 + 消息流 + 输入框的组合；嵌入业务页时用抽屉、侧栏或弹层承载，不得把普通业务页改造成聊天首页。

#### Scenario: 生成 AI 对话页
- **WHEN** 页面类型为 AI 对话工作台
- **THEN** 页面遵循会话栏、标题区、消息流、输入区的固定骨架，并复用 Element Plus X 的会话、消息与输入组件

#### Scenario: 业务页内嵌 AI 助手
- **WHEN** 普通业务页需要 AI 辅助能力
- **THEN** 通过抽屉、侧栏或弹层承载 AI 交互，原页面主体仍遵循其原有屏型配方

### Requirement: AI 对话直接采用 Element Plus X 的对话形态
AI 对话界面 SHALL 直接复用 Element Plus X 的对话组件与官方示例交互（会话栏、消息气泡列表、输入框、思考链等），组件名 MUST 以项目已安装版本的文档为准；SHALL NOT 另造一套气泡、输入框或会话列表样式。

#### Scenario: 生成 AI 对话页
- **WHEN** 需要实现 AI 对话页面或对话面板
- **THEN** 直接使用项目已安装版本的 Element Plus X 对话组件及其官方示例结构，只做必要的页面级布局

#### Scenario: 项目安装的 Element Plus X 版本不同
- **WHEN** 项目使用的 Element Plus X 主版本与示例中组件名不一致
- **THEN** 以项目 `package.json` 与已安装类型定义确认组件名和 API 后再使用

### Requirement: 每种屏型有固定配方
技能库 SHALL 为列表管理页、详情/表单页、数据看板、AI 对话页、AI 嵌入业务页提供屏型配方；每份配方 SHALL 规定页面骨架、区域与组件对应关系以及禁止事项。命中屏型的页面 MUST 沿用配方骨架，不得每页发明布局。

#### Scenario: 实现列表管理页
- **WHEN** 页面属于查询/列表/增删改查
- **THEN** 页面遵循列表管理页配方：业务页签之下是单行工具行、表格与右下分页，表格内部滚动，新增编辑走弹窗表单

### Requirement: 列表页采用工具行加表格的紧凑构图
列表管理页 SHALL 沿用现有后台的紧凑布局：顶部业务页签（如有）之下是一条工具行——左侧为真实业务区块标题，右侧并排搜索框、筛选项与操作按钮（主操作使用 Element Plus 主按钮）——随后是表格，右下角是分页。页面 SHALL NOT 在工具行与表格外加 hero、说明卡或额外装饰容器。

#### Scenario: 常见列表页
- **WHEN** 页面是列表管理页
- **THEN** 页签、工具行、表格、分页构成内容区，工具行内搜索与操作同排，新增/编辑仍走弹窗表单

### Requirement: 列表数据在表格内部滚动
列表页的表格 SHALL 占据剩余可视高度并在自身内部滚动，表头保持固定；分页 MUST 始终可见在表格下方。行数超出可视区时 MUST NOT 把分页顶出屏幕或让整页跟着滚动。

#### Scenario: 长列表
- **WHEN** 列表行数超过当前可视高度
- **THEN** 仅表格主体滚动，表头与分页保持可见

### Requirement: 页面标题层级受约束
页面 SHALL 只有一个页面级标题区。页签名称、工具行中的真实业务区块标题、表单标签属于功能文案，可以使用；装饰性 eyebrow 小标签、全大写小标题、装饰性编号标记、为每个区块强加的 section 标题 SHALL NOT 出现在页面中；区块划分应优先由组件自身的表头、标题或业务分组承担。

#### Scenario: 页面需要分组信息
- **WHEN** 页面内容需要分组
- **THEN** 使用 Element Plus 组件自带的分组能力或真实业务标题，不新增纯装饰性的小标题

### Requirement: 禁止模板化 AI 视觉套路
页面 SHALL NOT 使用蓝紫渐变 hero、玻璃拟态卡片、满屏同质圆角卡片、左侧彩色边框瓷砖、emoji 功能图标、无意义装饰图形或编造的指标数据；强调色每屏保持克制。

#### Scenario: 页面需要强调操作
- **WHEN** 页面需要突出一个主操作
- **THEN** 使用 Element Plus 的主按钮语义与组件默认语气，不额外叠加渐变、发光或自造强调色

### Requirement: 数据区五态齐全
所有拉取或接收数据的区域 SHALL 覆盖 loading、empty、error、populated、edge 五种状态；error MUST 与 empty 区分并提供可行动出口。状态 MUST 由数据驱动，不得只写模板里的假分支。

#### Scenario: 列表请求失败
- **WHEN** 列表数据请求失败
- **THEN** 展示错误说明与重试入口，而不是展示“暂无数据”的空态

### Requirement: 原型使用真实组件并可构建
原型产物 SHALL 是 Vue 3 + TypeScript 单文件组件，由真实 Element Plus 或 Element Plus X 组件组成，并 MUST 在项目依赖下真实构建与渲染通过；原型只能落在项目原型目录，不得写入生产源码目录。

#### Scenario: 提交原型前自检
- **WHEN** 智能体完成一页原型
- **THEN** 已用项目依赖构建并实际渲染截图，空白页、半截页或依赖缺失均视为未完成

### Requirement: 组件 API 必须核实
使用组件前，智能体 SHALL 依据项目已安装版本的官方文档或类型定义核实组件的 props、events、slots；SHALL NOT 凭记忆编造 API，SHALL NOT 使用 `tsweb`。无法核实时 MUST 停下并记录待确认项。

#### Scenario: 使用一个组件
- **WHEN** 需要写入某个 Element Plus 或 Element Plus X 组件
- **THEN** 其 props、events、slots 已从与项目版本一致的来源核实

### Requirement: 样式边界限定为页面级布局
页面自写样式 SHALL 只做页面级布局、自建区域与必要的排版；SHALL NOT 写裸颜色、字号、圆角去覆盖组件外观，SHALL NOT 用深度选择器修改组件内部。间距 MUST 使用主题或项目间距档位，不写随机像素值。

#### Scenario: 需要调整组件外观
- **WHEN** 页面想改变某个组件的外观
- **THEN** 优先使用组件公开的 props、slots 或主题变量；都没有时记录为待确认，而不是写样式覆盖
