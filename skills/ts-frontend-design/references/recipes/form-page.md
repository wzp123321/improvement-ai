# 屏型配方：表单页（Form）

> 挂在 `ts-frontend-design` 下的**屏型配方**，不单独触发；由该技能 Step 0 按屏型取用。
> 适用「新增 / 编辑 / 设置」等独立录入页面；字段少的增改可走列表页的 `el-dialog` + `el-form` 路径。

---

## 0. 先判定

| 输入 | 判定 |
| --- | --- |
| 独立的新增 / 编辑 / 设置页 | ✅ 用本配方 |
| 列表页里的新增 / 编辑弹窗 | ❌ 走 `references/recipes/list-page.md` 的弹窗路径 |
| 纯查看 | ❌ 走 `references/recipes/detail-page.md` |
| AI 对话 / AI 嵌入 | ❌ 走 `ai-chat.md` / `ai-embed.md` |

## 1. 骨架（不可重排）

```text
应用壳（项目已有；页面不重建）
└─ 内容区
   ├─ 页头：表单标题 + 返回（+ 可选说明）
   ├─ 表单主体：el-form
   │   ├─ 分组（真实业务分组；用 el-divider / 语义化 section 区分）
   │   ├─ el-form-item × N（label + 控件 + 校验提示）
   │   └─ 可选分组：el-collapse / el-steps（流程型表单）
   └─ 底部操作条：取消（默认按钮）→ 保存 / 提交（primary，带 loading）
```

## 2. 值源与组件核实

- 值源 = Element Plus 主题：`--el-*` 或组件默认；不写裸色值、字号、圆角。
- 页面级间距用 4px 档位或项目间距变量。
- 组件 API 走 `ts-components` skill 按安装版本核实，禁止凭记忆。
- 先看项目有没有统一的表单校验 / 提交 hook 或表单封装，优先复用。

## 3. 区域 → 组件

| 区域 | Element Plus 组件 | 说明 |
| --- | --- | --- |
| 页头 | 项目页头封装 / 语义化 `<header>` | 标题 + 返回；不叠多个标题层级 |
| 表单 | `el-form` + `el-form-item` | 统一 `label-width` / `label-position`；按项目惯例 |
| 文本 | `el-input`（`textarea` 用于多行） | placeholder 是补充提示，不替代 label |
| 选择 | `el-select` + `el-option`、`el-radio-group`、`el-checkbox-group`、`el-switch` | 布尔开关用 `el-switch`；选项多可用 `el-select` 搜索 |
| 日期 / 数字 | `el-date-picker`、`el-input-number` | 日期格式与范围按业务规则 |
| 上传 | `el-upload` | 校验类型 / 大小；只读回显用列表或 `el-image` |
| 分组 | `el-divider`（真实分组名）/ 语义化 `<section>` | 不用装饰性 eyebrow / 小标题 |
| 校验 | `el-form` 的 `rules` + `el-form-item` 的 `error` | 字段级提示；提交时滚动到首个错误（按项目惯例） |
| 动作 | `el-button`（默认 / primary） | 提交带 `loading` 防重复；取消前可提示未保存 |
| 反馈 | `ElMessage` / `ElMessageBox.confirm` | 成功与失败都明确告知 |
| 加载 | `el-skeleton` / `v-loading` | 编辑页加载已有数据时 |

## 4. 字段与校验

- 每个控件都有真实 label（`el-form-item` 的 `label` 或 `label` slot），**不拿 placeholder 当标签**。
- 必填项、类型、长度、范围由 `rules` 表达；错误文案说清楚「什么填错了 + 怎么改」。
- 关联字段（切换类型后字段变化）显隐逻辑清晰，切换后清掉不可见字段值（按业务）。
- 只读 / 禁用状态用组件 `disabled` / 只读能力，不靠 CSS 把它变灰。
- 长表单按业务分组，底部主操作常驻或吸底（按项目已有方案），不让用户找不到提交按钮。
- 提交在途 loading；成功 `ElMessage.success` 后按业务跳转或留在页面；失败保留用户输入并给出可操作提示。

## 5. 五态

| 状态 | 表现 |
| --- | --- |
| loading | 编辑页加载现有数据：`el-skeleton` 保留表单轮廓；提交：主按钮 `loading` |
| empty | 可选的空数据（如"还没有可选项"）用 `el-empty` 或选择框空态，不伪造选项 |
| error | 加载失败 `el-result` + 重试；校验错误就地显示在对应 `el-form-item` |
| populated | 字段有值（新建时为空但表单可填） |
| edge | 超长文本、最大长度、多选超限、上传失败、后端字段级错误回填、未保存离开提示 |

## 6. 禁止清单

- ❌ 在页面上再叠装饰性小标题、eyebrow 或说明卡片；只保留真实业务分组名。
- ❌ 拿 placeholder 当唯一标签；❌ 没有校验规则；❌ 提交无 loading 可重复点。
- ❌ 写裸颜色 / 字号 / 圆角去覆盖 `el-*`；`:deep()` 改组件内部。
- ❌ 用 `div` 手搭一套类似 input 的控件；❌ 直接 `fetch` / `axios` 绕过项目请求层（实现阶段）。

## 7. 自检

- [ ] 页头、分组表单、底部操作条顺序符合配方，没有多余装饰标题。
- [ ] 每个字段都有 label 与校验规则；placeholder 不是标签。
- [ ] 加载、错误、提交 loading、成功后跳转 / 提示、失败保留输入都覆盖。
- [ ] 分组只使用真实业务分组；没有卡片墙和装饰性编号。
- [ ] 只用 Element Plus 主题值，无裸值 / 无 `:deep()` / 无随机 px。
- [ ] 组件 API 按安装版本核实过。
