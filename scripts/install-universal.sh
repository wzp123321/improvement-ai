#!/usr/bin/env bash
# 把 dev-checklist.json 渲染成锚点块，扇出到各 AI 工具的全局规则入口。
# 幂等：只替换 BEGIN/END 之间的内容，不碰其他内容。
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DATA="${REPO_DIR}/shared/data/dev-checklist.json"
PYTHON="${PYTHON:-python}"
BEGIN='<!-- BEGIN dev-checklist (managed by improvement-ai) -->'
END='<!-- END dev-checklist -->'

TMPDIR_LOCAL="$(mktemp -d)"
BLOCK="${TMPDIR_LOCAL}/block.md"

# 渲染清单块：python 只输出到 stdout，落盘一律走 bash 重定向（加密环境要求）
"$PYTHON" - "$DATA" > "$BLOCK" <<'PY'
import json, sys
with open(sys.argv[1], encoding='utf-8') as f:
    items = [i for i in json.load(f)['items'] if i['severity'] != 'archived']
print('<!-- BEGIN dev-checklist (managed by improvement-ai) -->')
print('## 开发易错清单（全局规则）')
print()
print('写任何功能前逐条自检。反复踩到的条目执行 `detail hit <id>` 累加命中数，')
print('高频条目会被提升为硬规则。新增条目执行 `detail add "规则" --scene frontend`。')
print()
for sev, title in [('P0', '### P0（必查）'), ('P1', '### P1（按需）')]:
    group = [i for i in items if i['severity'] == sev]
    if not group:
        continue
    print(title)
    print()
    for i in group:
        mark = f" h={i['hits']}" if i['hits'] else ''
        print(f"- [{i['scene']}] {i['rule']}（`{i['id']}`{mark}）")
    print()
print('<!-- END dev-checklist -->')
PY

write_block() {
  local target="$1"
  mkdir -p "$(dirname "$target")"
  local tmp="${TMPDIR_LOCAL}/out"
  if [ -f "$target" ] && grep -qF "$BEGIN" "$target" 2>/dev/null; then
    # 先删掉所有旧块（含标记行），再追加拿到的一份 —— 自愈历史重复
    awk '
      index($0, "BEGIN dev-checklist") { skip = 1; next }
      index($0, "END dev-checklist")   { skip = 0; next }
      !skip { print }
    ' "$target" > "$tmp"
    cat "$tmp" > "$target"
    printf '\n' >> "$target"
    cat "$BLOCK" >> "$target"
    echo "updated   ${target}"
  elif [ -f "$target" ]; then
    printf '\n' >> "$target"
    cat "$BLOCK" >> "$target"
    echo "appended  ${target}"
  else
    cat "$BLOCK" > "$target"
    echo "created   ${target}"
  fi
}

# 五个全局入口 + 项目级兜底
targets=(
  "${HOME}/.claude/rules/dev-checklist.md"                 # Claude Code 用户级规则（官方全局 rules）
  "${HOME}/.cursor/rules/dev-checklist.mdc"                # Cursor 用户级规则
  "${HOME}/.trae/user_rules/dev-checklist.md"              # Trae 用户规则
  "${HOME}/AGENTS.md"                                      # 通用兜底（Codex/Aider 等）
)
for t in "${targets[@]}"; do write_block "$t"; done

# WorkBuddy MEMORY.md 注入有长度截断（用户原有「协作要点」已置顶防截断），
# 块必须插在协作要点之后的第一个 ## 标题前，追加到末尾会被截掉。
write_block_top() {
  local target="$1"
  local tmp="${TMPDIR_LOCAL}/out"
  if [ -f "$target" ] && grep -qF "$BEGIN" "$target" 2>/dev/null; then
    awk '
      index($0, "BEGIN dev-checklist") { skip = 1; next }
      index($0, "END dev-checklist")   { skip = 0; next }
      !skip { print }
    ' "$target" > "$tmp"
    cat "$tmp" > "$target"
  fi
  awk '
    FNR == NR { blk = blk $0 "\n"; next }
    !done && /^## / && $0 !~ /协作要点/ { printf "%s", blk; done = 1 }
    { print }
  ' "$BLOCK" "$target" > "$tmp"
  cat "$tmp" > "$target"
  echo "inserted  ${target}"
}

shopt -s nullglob
for m in "${HOME}"/.workbuddy/user-*/MEMORY.md; do write_block_top "$m"; done
shopt -u nullglob

echo
echo "完成：清单块已同步到全局规则入口。"
