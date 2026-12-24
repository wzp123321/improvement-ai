# 上游来源

- 技能：`reframe`
- 项目：[cursor/plugins · pstack](https://github.com/cursor/plugins/tree/main/pstack)，作者 Poteto / Lauren Tan
- 固定上游版本：[48669ee](https://github.com/cursor/plugins/blob/48669ee2546d78385e7ef9373fa389050f03b910/harness/pstack/claude-code/skills/reframe/SKILL.md)
- 许可：MIT，版权声明与许可全文见 `LICENSE-pstack.txt`

## 收入本仓时的调整

- 正文保持上游原文不变，描述改成中英双语，便于中文场景检索和触发。
- 移除 `disable-model-invocation: true`，让 DSH 可以根据描述主动加载，也可以由用户显式调用。
