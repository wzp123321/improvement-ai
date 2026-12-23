# 编码规范

> 本规范定义项目编码标准。所有新增/修改代码必须符合本规范。
>
> Vue 组件开发范式参见 references/rules/vue-standard.md。

---

## 一、核心原则

保持简单（KISS）、优先复用、最小修改、向后兼容、单一职责（SRP）。

**禁止**：Breaking Change、修改无关代码、重复实现已有能力、过度设计、调试代码。

---

## 二、TypeScript

**必须**：Strict Mode、`interface`/`type` 声明类型、不允许 `any`、优先 `unknown`、使用泛型、Props/Emits/Expose 带类型。

**禁止**：`any`、`var`、`eval`。

---

## 三、命名

| 类型 | 规范 | 示例 |
|------|------|------|
| 目录 | kebab-case | `order-manage` |
| Vue/TS 文件 | camelCase | `createForm.vue`、`usePagination.ts` |
| 组件名 | PascalCase | `OrderManage` |
| 变量/函数 | lowerCamelCase | `userInfo`、`getList` |
| 函数 | 动词 + 名词 | `updateStatus`、`handleSubmit` |
| 函数声明 | 默认 `const` 箭头函数 | `const getUser = async (id: string) => { … }` |
| 类型/接口 | PascalCase | `ListRow`、`QueryParams` |
| 全局常量 | UPPER_SNAKE_CASE | `SUCCESS_CODE` |
| 局部常量 | lowerCamelCase | `defaultFormData` |

> **命名约定说明**：目录 kebab-case、Vue/TS 文件 camelCase、组件 PascalCase 为团队既定约定，本表为**唯一权威**，其他文档（如 vue-standard）引用本表。

---

## 四、语法与风格

```typescript
// 声明：优先 const，其次 let
const name = 'hello';

// 模板字符串
const text = `${name}-${id}`;

// 对象字面量 + 展开
const merged = { ...defaults, ...overrides };

// 缩进 2 Space，单引号，分号由 Prettier 处理
if (success) {
  loadData();
} else {
  showError();
}

// ❌ var / 字符串拼接 / new Object() / for...in / 魔法数字
```

**函数**：单一职责、≤ 100 行、参数 ≤ 5 个、优先纯函数。禁止深层嵌套（> 3 层）。

**函数声明风格（团队约定）**：

- 默认使用 `const` 箭头函数：`const getUser = async (id: string) => { … }`。
- 仅以下情况允许 `function` 声明或方法简写：需要函数提升（在声明之前调用）、生成器函数 `function*`、需要自己的 `this` / `arguments`、对象方法简写。
- 不使用没有上述理由的 `function foo() {}`；例外在评审中注明原因。

```ts
// ✅ 默认
const getList = async (params: QueryParams) => { … };

// ✅ 例外：需要提升
function initForm() { … }

// ❌ 无理由使用 function 声明
function getList(params: QueryParams) { … }
```

---

## 五、Import

```typescript
// 顺序：第三方 → @/ 别名 → 相对路径
import { ref, watch } from 'vue';
import { request } from '@/utils/request';
import { getList } from '@/apis/orderManage/index';
import CreateForm from './modules/createForm.vue';
import { SEARCH_PARAMS } from './constant';

// ❌ import * as api from '@/apis/xxx';        // 通配导入
// ❌ import { something } from 'lodash';        // 非 lodash-es
```

---

## 六、注释

```typescript
/** 公共函数 */
/**
 * @description 获取用户列表
 * @param params 查询参数
 * @returns 用户列表
 */
export function getUserList(params: QueryParams) { ... }

/** @module orderManage */
/** @component 订单管理列表页 */

// ❌ 无意义注释、裸 TODO
```

---

## 七、CSS

小写 kebab-case、2 空格、属性独占行末尾分号、嵌套 ≤ 3 层、`scoped` 隔离、优先 CSS Token（Element Plus 的 `--el-*` 或项目已有间距变量）。

```css
.form-container {
  padding: 16px; /* 页面级间距按 4px 档位或项目间距变量 */
  font-size: var(--el-font-size-base);
}
/* ❌ 随机像素值、写死颜色/字号覆盖组件、不写分号、不写 scoped */
```

---

## 八、安全

用户输入校验 + XSS 防护、敏感信息脱敏、上传校验类型/后缀/大小。
**禁止**：`innerHTML` 拼接用户输入、动态执行脚本。

---

## 九、检查

```bash
npm run lint && npm run lint:css && npm run ts-check && npm run build
```

> 上列为示例命令名，以项目 `package.json` 为准。**编码约定必须落到可执行的 lint 规则**（见 §十一）；只写在文档里不视为生效。
>
> 这些是**开发完成后打包 / 集成验证阶段**的全量门命令：开发过程中不运行、也不后台启动 typecheck / 编译 / lint / build / 测试，只做静态自检；打包阶段由指定验证者统一执行一次，报错再修。验证时机见 `references/rules/verification-scheduling.md`。

---

## 十、禁止事项

| 类别 | 内容 |
|------|------|
| 类型 | `any`、`var`、`eval`、`for...in` |
| 调试 | `console.log`、`debugger` |
| 结构 | 魔法数字、重复代码、超长函数、深层嵌套 |
| 修改 | 无关模块、公共 API（未经评估） |
| 导入 | 通配 `import *`、非 `lodash-es` 的 lodash |
| 样式 | 随机像素、写死颜色/字号/圆角覆盖组件、不写 scoped |

---

## 十一、规范落地（必须可执行）

以下约定应由项目的 ESLint / stylelint 规则阻断，而不是只靠评审记忆：

| 约定 | 建议规则 |
|---|---|
| 函数声明默认 `const` 箭头函数 | ESLint `func-style`（expression 风格）+ `prefer-arrow-callback`；例外写注释或 eslint-disable 并说明原因 |
| 命名大小写（变量 / 函数 lowerCamelCase、类型 PascalCase、组件 PascalCase） | `@typescript-eslint/naming-convention` |
| 禁止 `any` | `@typescript-eslint/no-explicit-any` |
| 禁止裸色值 / 随机字号（样式） | stylelint `declaration-property-value-disallowed-list` 或 `stylelint-declaration-strict-value`，只允许 `--el-*` / 项目 token / 例外名单 |
| 重复代码 / 魔法数字 | ESLint 复杂度 / 常量规则（按项目实际启用） |

- 规则必须写进项目配置文件并在 CI / 本地检查中**阻断**；规范文档与 lint 规则冲突时以更严格的为准，并同步修正文档。
- 项目暂时无法运行 lint 时，评审者必须逐项人工核对并在评审记录中写明「未运行 lint」及原因。
