#!/usr/bin/env bash
# detail CLI 自测：数据写入临时文件，且跳过各工具扇出，不污染本机
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DETAIL="${REPO_DIR}/scripts/detail"
PYTHON="${PYTHON:-python}"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

DATA_UNIX="$TMP/dev-checklist.json"
printf '{"items": []}\n' > "$DATA_UNIX"
export DETAIL_DATA="$(cygpath -w "$DATA_UNIX")"
export DETAIL_SKIP_INSTALL=1
export PYTHON

pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1" >&2; exit 1; }
count() { "$PYTHON" -c "import json,sys;print(len(json.load(open(sys.argv[1],encoding='utf-8'))['items']))" "$DETAIL_DATA"; }

out="$("$DETAIL" add "规则一：搜索框必须防抖" --scene frontend --topic form)"
echo "$out" | grep -q '^added' || fail "add"
[ "$(count)" = "1" ] || fail "add 后条数"
ID="$(echo "$out" | awk '{print $2}')"

"$DETAIL" add "规则一：搜索框必须防抖" --scene frontend --topic form | grep -q '^exists' || fail "重复 add 应返回 exists"
[ "$(count)" = "1" ] || fail "重复 add 不应新增"
pass "add / 幂等去重"

out="$("$DETAIL" add "规则二：表单校验" --scene frontend --topic form --trigger "防抖,搜索")"
ID2="$(echo "$out" | awk '{print $2}')"
"$PYTHON" - "$DETAIL_DATA" "$ID2" <<'PY' || fail "显式 trigger"
import json, sys
items = json.load(open(sys.argv[1], encoding='utf-8'))['items']
it = next(i for i in items if i['id'] == sys.argv[2])
assert it['trigger'] == ['防抖', '搜索'], it['trigger']
PY
pass "显式 --trigger"

if "$DETAIL" add "坏场景" --scene not-exist >/dev/null 2>&1; then fail "非法 scene 应报错"; fi
if "$DETAIL" add "坏等级" --severity P9 >/dev/null 2>&1; then fail "非法 severity 应报错"; fi
pass "参数校验"

if "$DETAIL" add "含锚点 dev-checklist 的规则" >/dev/null 2>&1; then fail "锚点文本应被拒绝"; fi
if "$DETAIL" add $'多行\n规则' >/dev/null 2>&1; then fail "换行应被拒绝"; fi
if "$DETAIL" add "含 <!-- 注释" >/dev/null 2>&1; then fail "HTML 注释应被拒绝"; fi
pass "注入转义拦截"

"$DETAIL" update "$ID" --rule "规则一：搜索框需 300ms 防抖" >/dev/null
"$PYTHON" - "$DETAIL_DATA" "$ID" <<'PY' || fail "update 保持 id"
import json, sys
items = json.load(open(sys.argv[1], encoding='utf-8'))['items']
it = next(i for i in items if i['id'] == sys.argv[2])
assert it['rule'] == '规则一：搜索框需 300ms 防抖'
PY
pass "update 保持 id"

"$DETAIL" hit "$ID" >/dev/null
"$DETAIL" hit "$ID" >/dev/null
"$DETAIL" hit "$ID" >/dev/null
"$PYTHON" - "$DETAIL_DATA" "$ID" <<'PY' || fail "3 次命中晋升 P0"
import json, sys
items = json.load(open(sys.argv[1], encoding='utf-8'))['items']
it = next(i for i in items if i['id'] == sys.argv[2])
assert it['severity'] == 'P0', it['severity']
PY
pass "hit / 晋升 P0"

"$PYTHON" - "$DETAIL_DATA" "$ID2" <<'PY'
import json, sys
from datetime import date, timedelta
path, rid = sys.argv[1:3]
data = json.load(open(path, encoding='utf-8'))
it = next(i for i in data['items'] if i['id'] == rid)
it['created'] = (date.today() - timedelta(days=400)).isoformat()
it['hits'] = 0
it['last_hit'] = None
open(path, 'w', encoding='utf-8').write(json.dumps(data, ensure_ascii=False, indent=2) + '\n')
PY
"$DETAIL" refresh >/dev/null
"$PYTHON" - "$DETAIL_DATA" "$ID2" <<'PY' || fail "过期归档"
import json, sys
it = next(i for i in json.load(open(sys.argv[1], encoding='utf-8'))['items'] if i['id'] == sys.argv[2])
assert it['severity'] == 'archived', it['severity']
PY
pass "refresh / 过期归档"

"$DETAIL" restore "$ID2" >/dev/null
"$PYTHON" - "$DETAIL_DATA" "$ID2" <<'PY' || fail "restore 恢复原等级"
import json, sys
it = next(i for i in json.load(open(sys.argv[1], encoding='utf-8'))['items'] if i['id'] == sys.argv[2])
assert it['severity'] == 'P1', it['severity']
PY
pass "restore"

"$DETAIL" rm "$ID2" >/dev/null
[ "$(count)" = "1" ] || fail "rm 后条数"
pass "rm"

"$DETAIL" doctor >/dev/null || fail "doctor 正常数据"
pass "doctor 正常数据"

printf '{bad json' > "$DATA_UNIX"
if "$DETAIL" doctor >/dev/null 2>&1; then fail "doctor 应发现坏 JSON"; fi
pass "doctor 坏数据"

echo "ALL PASSED"
