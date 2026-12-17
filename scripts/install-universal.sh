#!/usr/bin/env bash
# 把 dev-checklist.json 渲染成三级加载结构：
#   L0 常驻块 → 扇出到各工具全局入口（P0 前 15 条 + 触发表，控制在 25 行内）
#   L1 各层 _index.md → 任务涉及该层时读
#   L2 topic 分片 → 按触发表精确读
# 幂等：只替换 BEGIN/END 之间的内容，不碰其他内容。
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DATA="${REPO_DIR}/shared/data/dev-checklist.json"
SCENES="${REPO_DIR}/shared/data/scenes"
PYTHON="${PYTHON:-python}"
BEGIN='<!-- BEGIN dev-checklist (managed by improvement-ai) -->'
END='<!-- END dev-checklist -->'
P0_LIMIT=15

TMPDIR_LOCAL="$(mktemp -d)"
BLOCK="${TMPDIR_LOCAL}/block.md"

# Windows 路径转成正斜杠形式，供模型用 Read 工具访问
if command -v cygpath >/dev/null 2>&1; then
  REPO_DISPLAY="$(cygpath -m "$REPO_DIR")"
else
  REPO_DISPLAY="$REPO_DIR"
fi

# ---- L0 常驻块 ----
"$PYTHON" - "$DATA" "$REPO_DISPLAY" "$P0_LIMIT" > "$BLOCK" <<'PY'
import json, sys
path, repo, limit = sys.argv[1], sys.argv[2], int(sys.argv[3])
with open(path, encoding='utf-8') as f:
    items = [i for i in json.load(f)['items'] if i['severity'] != 'archived']
p0 = sorted([i for i in items if i['severity'] == 'P0'], key=lambda i: -i['hits'])[:limit]
print('<!-- BEGIN dev-checklist (managed by improvement-ai) -->')
print('## 开发易错清单（L0 必查）')
print()
if p0:
    print(f'下列 P0 共 {len(p0)} 条，写任何功能前先过一遍；踩到就执行 `improvement-ai hit <id>`。')
else:
    print('清单为空：遇到可复用的易错细节时用 `improvement-ai add` 收录；收录后自动生效。')
print(f'按任务类型读分片：{repo}/shared/data/scenes/ （见下方触发表）。')
print()
for i in p0:
    print(f"- [{i['scene']}/{i['topic']}] {i['rule']}（`{i['id']}`）")
print()
print('### 按需加载（L1/L2）')
print('- 前端表单/输入 → frontend/form.md；列表/分页 → frontend/list.md；防抖/loading → frontend/interaction.md')
print('- 后端接口/入参 → backend/api.md；枚举/字段/时间 → backend/data.md；权限 → backend/auth.md')
print('- 产品设计：需求口径 → product/scope.md；流程 → product/flow.md；文案 → product/copy.md；文档写作 → product/doc.md')
print('- 任何任务 → common.md；完整数据 → shared/data/dev-checklist.json')
print('<!-- END dev-checklist -->')
PY

# ---- L1/L2 分片渲染 ----
"$PYTHON" - > "${TMPDIR_LOCAL}/specs" <<'PY'
specs = [
    ('frontend', '_index', 'frontend/_index.md'), ('frontend', 'form', 'frontend/form.md'),
    ('frontend', 'list', 'frontend/list.md'), ('frontend', 'interaction', 'frontend/interaction.md'),
    ('backend', '_index', 'backend/_index.md'), ('backend', 'api', 'backend/api.md'),
    ('backend', 'data', 'backend/data.md'), ('backend', 'auth', 'backend/auth.md'),
    ('product', '_index', 'product/_index.md'), ('product', 'scope', 'product/scope.md'),
    ('product', 'flow', 'product/flow.md'), ('product', 'copy', 'product/copy.md'),
    ('product', 'doc', 'product/doc.md'),
    ('common', 'common', 'common.md'),
]
for s, t, p in specs:
    print(f"{s}|{t}|{p}")
PY

while IFS='|' read -r scene topic rel; do
  # Windows 下 python print 输出 CRLF，read 会把 \r 留在末字段 → 文件名带 \uf00d
  rel="${rel%$'\r'}"; scene="${scene%$'\r'}"; topic="${topic%$'\r'}"
  [ -z "$rel" ] && continue
  mkdir -p "$(dirname "${SCENES}/${rel}")"
  "$PYTHON" - "$DATA" "$scene" "$topic" > "${SCENES}/${rel}" <<'PY'
import json, sys
path, scene, topic = sys.argv[1:4]
with open(path, encoding='utf-8') as f:
    items = json.load(f)['items']
items = [i for i in items if i['severity'] != 'archived']
if topic == '_index':
    items = [i for i in items if i['scene'] == scene]
    title = f"# L1 · {scene} 层索引"
    tip = f"本层共 {len(items)} 条。按任务类型读下方 topic 分片；全部都要看时读本文件即可。"
elif topic == 'common':
    items = [i for i in items if i['scene'] == 'common']
    title = "# L2 · common 跨层通用"
    tip = "任何写码任务都适用。"
else:
    items = [i for i in items if i['scene'] == scene and i['topic'] == topic]
    title = f"# L2 · {scene}/{topic}"
    tip = "按触发关键词命中本分片时读；未命中不必读。"
print(title); print(); print(tip); print()
print("> 本文件由 `improvement-ai install` 从 JSON 渲染，勿手改。")
print()
for sev in ('P0', 'P1'):
    group = [i for i in items if i['severity'] == sev]
    if not group:
        continue
    group.sort(key=lambda i: -i['hits'])
    print(f"## {sev}")
    print()
    for i in group:
        mark = f" h={i['hits']}" if i['hits'] else ''
        trig = '、'.join(i.get('trigger', []))
        print(f"- {i['rule']}（`{i['id']}`{mark}）")
        if trig:
            print(f"  触发：{trig}")
    print()
PY
done < "${TMPDIR_LOCAL}/specs"
echo "rendered  $(wc -l < "${TMPDIR_LOCAL}/specs") 个分片 → ${SCENES}"

# ---- 扇出 L0 块 ----
write_block() {
  local target="$1"
  mkdir -p "$(dirname "$target")"
  local tmp="${TMPDIR_LOCAL}/out"
  if [ -f "$target" ] && grep -qF "$BEGIN" "$target" 2>/dev/null; then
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

targets=(
  "${HOME}/.claude/rules/dev-checklist.md"
  "${HOME}/.cursor/rules/dev-checklist.mdc"
  "${HOME}/.trae/user_rules/dev-checklist.md"
  "${HOME}/AGENTS.md"
)
for t in "${targets[@]}"; do write_block "$t"; done

# WorkBuddy MEMORY.md 注入有截断，块插到「协作要点」后的第一个 ## 标题前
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

# ---- 全局 CLI wrapper（~/bin 已在 PATH，无需 cd 到仓库）----
mkdir -p "${HOME}/bin"
WRAPPER="${HOME}/bin/improvement-ai"
cat > "$WRAPPER" <<EOF
#!/usr/bin/env bash
# 由 improvement-ai 安装器生成，勿手改。换机重装自动更新路径。
exec "${REPO_DIR}/scripts/detail" "\$@"
EOF
chmod +x "$WRAPPER"
# 清理旧别名，保证命令行只有 improvement-ai
rm -f "${HOME}/bin/detail"
echo "created   ${WRAPPER}  (bash 全局命令 improvement-ai)"

# ---- PowerShell / cmd 入口：improvement-ai.cmd ----
# bash 脚本不能被 PowerShell/cmd 直接执行；生成 .cmd 借 Git Bash 运行。
# 关键：先设 MSYSTEM=MINGW64 + 把 MinGW usr/bin 前置进 PATH，脚本里的
# #!/usr/bin/env bash、dirname、python 才能解析。路径全部动态探测，
# 换机或 WorkBuddy/PortableGit 升级后跑一次 install 即自愈。
if command -v cygpath >/dev/null 2>&1; then
  BASH_WIN="$(cygpath -w "$(command -v bash)")"
  MINGW_BIN="$(cygpath -w /usr/bin)"
  WRAPPER_MIX="$(cygpath -m "$WRAPPER")"
  PYTHON_WIN="$(cygpath -m "$(command -v python)")"
  CMD_WRAPPER="${HOME}/bin/improvement-ai.cmd"
  cat > "$CMD_WRAPPER" <<EOF
@echo off
setlocal
set "MSYSTEM=MINGW64"
set "PATH=${MINGW_BIN};%PATH%"
set "PYTHON=${PYTHON_WIN}"
"${BASH_WIN}" "${WRAPPER_MIX}" %*
endlocal
EOF
  echo "created   ${CMD_WRAPPER}  (PowerShell/cmd 命令 improvement-ai)"
fi

echo
echo "完成：L0 已同步到 5 个全局入口；L1/L2 分片在 ${SCENES}；bash 命令 improvement-ai 与 PowerShell 命令 improvement-ai.cmd 均已就位。"
echo "首次配置 PowerShell：把 ${HOME}/bin 加入用户 PATH（install 不自动改系统 PATH）。"
