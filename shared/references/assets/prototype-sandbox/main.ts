// 原型沙箱入口 —— 随原型一起放在 <项目根>/prototype/。
// 它只做三件事：引组件库、整体安装、挂载当前原型。不要在这里写业务逻辑。
//
// 与项目 src/main.ts 的关系：**照它抄**。组件库的引入路径、主题 CSS、语言包、
// 全局指令与按需/整体安装方式，项目怎么引这里就怎么引——原型要验证的是
// 「在项目里长什么样」，沙箱自己另挑一套引法就失去了这个意义。

import { createApp } from 'vue'

// Element Plus：整体安装 + 默认主题样式。
// 如果项目 src/main.ts 使用了 zh-cn locale、全局指令或按需自动导入，按其写法调整。
import ElementPlus from 'element-plus'
import 'element-plus/dist/index.css'

// Element Plus X：AI 对话场景组件（对话页 / AI 嵌入业务页才需要）。
// 若项目使用 v2，请按已安装版本的导出与文档调整引入名（例如输入组件可能是 XSender）。
import ElementPlusX from 'vue-element-plus-x'

// ⚠ 每次换原型只改这一行（指向当前要预览的 .vue）。
import Prototype from './S01_页面名.vue'

const app = createApp(Prototype)
app.use(ElementPlus)
app.use(ElementPlusX)
app.mount('#app')
