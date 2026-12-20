#!/usr/bin/env bash
# Smoke test for `rasa check` CV-001..004 and `rasa adopt` on a synthetic scratch Element.
# Run from the repo root: test/adopt-smoke.sh   (exits non-zero on the first failed assertion)
# The scratch Element lives in a mktemp dir under $TMPDIR and is left for the OS to clean up.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
rasa="$here/content/bin/rasa"
s=$(mktemp -d)
core="$s/e/.rasa/kit/core"
mkdir -p "$core" "$s/e/content/skills" "$s/e/bin"
cp -R "$here/rasa.json" "$here/content" "$here/bin" "$core/"
cp -R "$here/content/skills/handoff" "$s/e/content/skills/"      # identical copy → deletable
cp -R "$here/content/skills/sync" "$s/e/content/skills/"
echo "local edit" >> "$s/e/content/skills/sync/SKILL.md"          # modified copy → manual
echo "#!/bin/sh" > "$s/e/bin/init"                                # not core's
cat > "$s/e/rasa.json" <<J
{"contract_version": "1.3.0", "name": "rasa.domain.scratch", "version": "0.1.0", "kind": "domain",
 "requires": {}, "element": {"files": [{"from": "content/skills/handoff/", "to": ".claude/skills/handoff/", "policy": "directory-mirror"},
 {"from": "content/skills/sync/", "to": ".claude/skills/sync/", "policy": "directory-mirror"}]}}
J
cd "$s/e"
fail() { echo "FAIL: $1"; exit 1; }
out=$("$rasa" check --element || true)
for id in CV-001 CV-002 CV-003 CV-004; do grep -q "$id" <<<"$out" || fail "check does not report $id"; done
"$rasa" adopt >/dev/null
[ -d content/skills/handoff ] || fail "dry run deleted a skill"
"$rasa" adopt --apply --bump minor >/dev/null || true
[ ! -d content/skills/handoff ] || fail "identical copy not deleted"
[ -f content/skills/sync/SKILL.md ] || fail "modified copy was deleted"
cmp -s bin/init "$core/bin/init" || fail "bin/init not replaced"
grep -q '"rasa.core"' rasa.json || fail "requires rasa.core not added"
grep -q '"version": "0.2.0"' rasa.json || fail "minor bump missing"
out=$("$rasa" check --element || true)
grep -q "CV-001: content/skills/sync" <<<"$out" || fail "modified copy should still fail CV-001"
if grep -q "CV-002\|CV-003" <<<"$out"; then fail "CV-002/003 still reported after adopt"; fi
echo "OK adopt-smoke"
