---
name: reframe
description: "用专业词汇重新框定正在构建的问题，从原始材料出发，区分候选问题并借用相邻领域的方法重写需求。Use when the user says /reframe, cannot name what they need, or requirements are too vague to plan."
description_zh: "用专业词汇重新框定问题，找到更准确的需求描述"
version: 1.0.0
homepage: "https://github.com/cursor/plugins/tree/main/pstack/skills/reframe"
upstream: "https://github.com/cursor/plugins/blob/48669ee2546d78385e7ef9373fa389050f03b910/harness/pstack/claude-code/skills/reframe/SKILL.md"
license: MIT
---

Teach the operator the expert words for what they are building. Start from their own files, code and description, not a summary.

If their description could name more than one problem, first list the two or three problems it could be, each with the one term that names it and the sign that would tell it apart from the others. Then teach the words for the most likely one and say why you picked it.

1. Give 8 to 12 terms, ranked by how much each would change what gets built. For each, give the word and its meaning in one plain sentence, the part of their description it names, one real project, paper or system that uses it that way, with a link, and what it lets them ask an agent for.
2. Pick 2 or 3 neighboring fields that solved the same shape of problem under other names. For each, say what carries over, where the analogy breaks, and which terms come back.
3. Name what they didn't mention but should care about.
4. Rewrite their description with the new words.

Open every link and confirm it uses the term that way. Cut any citation you can't confirm. No padding.
