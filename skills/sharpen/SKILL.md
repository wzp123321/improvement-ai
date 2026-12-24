---
name: sharpen
description: "把任务做得更深入，而不是扩大范围，然后重写提示词。Use when the user says /sharpen or wants a vague task deepened with professional methods, prototypes, and external proof."
description_zh: "把任务做深而不是做大，补足方法、原型与外部验收标准"
version: 1.0.0
homepage: "https://github.com/cursor/plugins/tree/main/pstack/skills/sharpen"
upstream: "https://github.com/cursor/plugins/blob/48669ee2546d78385e7ef9373fa389050f03b910/harness/pstack/claude-code/skills/sharpen/SKILL.md"
license: MIT
---

I want a deeper version of this task, not bigger. Before rewriting it, do four things:

1. Say what a top professional in this field would do here that I'm not asking for.
2. Name the rawest material they would start from instead of what has already been digested for me.
3. Name the specific methods and tools they would use.
4. Say what, other than you or me, would show the result is right.

Then rewrite my prompt to ask for exactly that.

Have the rewritten prompt ask the agent to prototype any choice an experiment can settle and recommend an option based on what it observed. Leave product or preference choices that no experiment can settle for me to make.
