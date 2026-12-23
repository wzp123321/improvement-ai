# 屏型配方：列表管理页（List / CRUD）

> 挂在 `ts-frontend-design` 下的**屏型配方**，不单独触发；由该技能 Step 0 按屏型取用。
> 适用「XX 列表 / XX 管理 / XX 查询 / 增删改查」这类**默认中后台页**。
> 视觉基准：团队提供的常见后台表格页截图——顶栏、左侧导航、多页签由现有应用壳提供，页面只填内容区。

---

## 0. 先判定

| 输入 | 判定 |
| --- | --- |
| 「XX 列表 / 管理页 / 查询 / 增删改查」 | ✅ 用本配方 |
| 「详情 / 明细 / 档案」 | ❌ 改走 `references/recipes/detail-page.md` |
| 「新增 / 编辑 XX」独立页 | ❌ 改走 `references/recipes/form-page.md` |
| 「看板 / 首页指标 / 驾驶舱」 | ❌ 改走 `references/recipes/dashboard.md` |
| 「AI 助手 / 对话」 | ❌ 改走 `references/recipes/ai-chat.md` 或 `ai-embed.md` |

这是 Element Plus 中后台的默认屏型。**禁止每页发明布局**。

## 1. 骨架（不可重排）

```text
应用壳（项目已有：顶栏 / 左侧导航 / 多页签；页面不重建）
└─ 内容区
   ├─ 业务页签（可选，如「填报管理 / 表单管理」）
   ├─ 工具行（单行）
   │   ├─ 左：真实业务区块标题（如「全部填报」，可省）
   │   └─ 右：搜索框 → 筛选项 → 次操作按钮 → 主操作按钮
   ├─ 表格区（占满剩余高度，表头固定，主体内部滚动）
   └─ 分页（右下，始终可见）
```

新增 / 编辑：`el-dialog` > `el-form`；查看详情：`el-drawer` + `el-descriptions` 或独立详情页。

**这是截图确认过的布局，不要拆成"页头 + 查询卡片 + 工具条卡片 + 表格卡片"，也不要在工具行中间插入宣传/说明区。**

## 2. 值源与组件核实

- 值源 = **Element Plus 主题**：颜色 / 字号 / 圆角 / 阴影用 `--el-*` 或组件默认；页面不写裸 hex、不新建第二套 token。
- 页面级间距按 4px 档位或项目已有间距变量；不写随机 px。
- 组件 API 走 `ts-components` skill，按项目安装版本的类型定义或官方文档核实，**禁止凭记忆**。
- 若项目已有 `src/components/` 的页头、查询区、表格封装，优先复用其封装；本配方给的是不偏离这些封装的区域结构。

## 3. 区域 → 组件

| 区域 | Element Plus 组件 | 说明 |
| --- | --- | --- |
| 业务页签 | `el-tabs` + `el-tab-pane` | 仅当有多个列表/业务视图时；纯切换可用路由 query，按项目惯例 |
| 区块标题 | 页面内文本（项目已有 class 优先） | 真实业务标题，如「全部填报」；不是装饰性 eyebrow |
| 搜索 | `el-input`（可加 `clearable`、搜索图标） | placeholder 写明搜索对象，如「搜索填报名称」 |
| 筛选 | `el-select` / `el-date-picker` 等 | 一行并排；默认值用 "全部…" |
| 次操作 | `el-button`（默认） | 如「新增文件夹」 |
| 主操作 | `el-button type="primary"` | 每屏尽量 ≤1 个，如「新增填报」 |
| 表格 | `el-table` + `el-table-column` | 固定表头、内部滚动；列宽优先 `min-width`，长文本 `show-overflow-tooltip` |
| 状态列 | `el-tag` | 语义色 + 文字（启用 / 已暂停 / …），颜色不是唯一信号 |
| 行操作 | `el-button link type="primary"` 等 | 如查看 / 编辑 / 暂停；危险操作 `link type="danger"` |
| 空态 | `el-table` 的 `#empty` + `el-empty` | 空态与错误态分开 |
| 加载态 | `v-loading` 或 `el-skeleton` | 保留表格尺寸，不塌陷 |
| 错误态 | `el-result`（表格区域外，带重试） | 不要塞进 `#empty` |
| 分页 | `el-pagination` | 右下；`total / sizes / prev / pager / next / jumper` 按项目需要 |
| 新增 / 编辑 | `el-dialog` > `el-form` + `el-form-item` | 字段多为弹窗；长表单可独立 `form-page` |
| 删除 / 危险操作 | `ElMessageBox.confirm` + `ElMessage` | 写清后果；操作有 loading 防重复 |
| 图标 | `@element-plus/icons-vue` | 不手写图标 path，不用 emoji 当功能图标 |

## 4. 工具行布局

- 单行：`display: flex; align-items: center; justify-content: space-between; gap` 的页面级容器；右侧控件 `flex-wrap: wrap` 以防窄屏溢出，**不要靠 `:deep()` 改组件内部**。
- 左侧业务标题与右侧控件垂直居中；搜索框宽度按截图的常规尺寸走项目变量，不写随机像素。
- 工具行不套独立 `el-card`；表格外层按项目已有容器处理，不新增装饰卡片。
- **追加新按钮前先检查**：它是否只是装饰？每多一个主按钮都会稀释主操作。

## 5. 表格内部滚动（硬要求）

目标是：**表头固定，只有表格主体滚动，分页始终在屏幕内**。

- 页面内容区用 `height: 100%` / `flex: 1` 拿满可用高度；内部纵向 flex：页签 `flex: none` → 工具行 `flex: none` → 表格区 `flex: 1; min-height: 0` → 分页 `flex: none`。
- 表格区内的 `el-table` 设置可计算的高度（`height="100%"` 或项目现有写法；如项目用像素/`max-height` 方案则沿用项目方案）。**关键是父容器有确定高度、表格自己负责滚动**。
- 不要给 `body` / 整页加 `overflow: auto` 来"补"长列表；不要让分页随行数被顶出可视区。
- 长文本用 `show-overflow-tooltip` 或固定列宽处理，避免行高失控。
- 固定列 / 操作列按需使用 `fixed="right"`，但不要把所有列都固定。

## 6. 五态与交互

| 状态 | 表现 |
| --- | --- |
| loading | 表格区域显示 loading（`v-loading` 或骨架），表头与工具栏保持稳定尺寸 |
| empty | 表格 `#empty` 展示 `el-empty` + 可行动出口（如「新增填报」）；文案区分「还没有数据」与「筛选无结果」 |
| error | 表格区展示 `el-result` 错误态（发生了什么 + 可知原因 + 重试）；不要与空态相同 |
| populated | 正常数据行；状态、操作、分页信息完整 |
| edge | 长列表滚动、长文本省略、无权限操作隐藏/禁用、超大页码；筛选后结果为空回到 empty 的对应文案 |

- 筛选变更、关键字搜索、每页条数变化后页码回到第 1 页（按项目既有 useTable 等逻辑）。
- 分页切换、筛选请求在途时有 loading；请求失败给出可重试提示。
- 删除 / 暂停等危险操作先 `ElMessageBox.confirm`，成功 `ElMessage.success` 并刷新列表；失败保留现场。
- 状态由 mock 数据（原型）或真实请求（实现）驱动，**不得只在模板里写假的 `v-if` 分支**。

## 7. 禁止清单

- ❌ 在工具行外加 hero、说明卡、统计卡或额外标题层级。
- ❌ 装饰性 eyebrow / 全大写小标题 / 01-02 编号 / 每块一个 section 标题。
- ❌ 把查询区做成独立大卡片，或让查询控件竖向铺满。
- ❌ 写裸色值、字号、圆角覆盖 `el-*`；使用 `:deep()`。
- ❌ 为了让分页可见而把整页做成滚动；❌ 让表格高度随行数无限撑高。
- ❌ 把错误态塞进空态；❌ 使用静态数据绕过 loading / 空 / 错状态。
- ❌ 编造指标或客户名；示例数据不标注。
- ❌ 用 emoji 作文档/按钮图标，或手写图标 svg path。

## 8. 自检

- [ ] 业务页签 → 单行工具行 → 表格 → 右下分页，顺序与参考截图一致。
- [ ] 顶栏 / 侧栏 / 多页签没有在页面里重画。
- [ ] 工具行左侧是真实业务标题，右侧搜索 / 筛选 / 次操作 / 主操作并排；没有多余卡片与装饰标题。
- [ ] **表格固定表头、主体内部滚动、分页始终可见**（长列表截图/实测确认）。
- [ ] 列宽、长文本省略、状态标签、操作列 hover/键盘焦点可用。
- [ ] loading / empty / error / populated / edge 五态齐全，error ≠ empty。
- [ ] 新增/编辑走 `el-dialog` + `el-form`；删除有二次确认。
- [ ] 没有写颜色/字号/圆角覆盖组件，没有 `:deep()`，没有随机 px。
- [ ] 所有组件 API 按安装版本核实过，未凭记忆编造。
