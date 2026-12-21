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

# Known-template deletion: a copy whose hash is in KNOWN_TEMPLATE_COPIES goes (skill + legacy seed), a fork edit stays.
t=$(mktemp -d)
mkdir -p "$t/content/skills/promote" "$t/content/skills/codify" "$t/seed" "$t/.rasa/kit/core"
cp -R "$here/rasa.json" "$here/content" "$here/bin" "$t/.rasa/kit/core/"
echo "template copy of promote" > "$t/content/skills/promote/SKILL.md"
echo "forked codify" > "$t/content/skills/codify/SKILL.md"
echo "legacy deployment seed" > "$t/seed/rasa-deployment.md.template"
cat > "$t/rasa.json" <<J
{"contract_version": "1.4.0", "name": "rasa.domain.scratch2", "version": "0.1.0", "kind": "domain",
 "requires": {"elements": [{"name": "rasa.core", "version": ">=0.7.0"}]}, "rasa": {"corpora": []},
 "element": {"files": [{"from": "content/skills/promote/", "to": ".claude/skills/promote/", "policy": "directory-mirror"}]},
 "seed": {"files": [{"from": "seed/rasa-deployment.md.template", "to": ".claude/rasa-deployment.md", "policy": "skip-if-exists"}]}}
J
(cd "$t" && git init -q && git add -A -f . >/dev/null 2>&1; true)
python3 - "$here" "$t" <<'P'
import importlib.machinery, importlib.util, sys
here, t = sys.argv[1:]
loader = importlib.machinery.SourceFileLoader("rasa", here + "/content/bin/rasa")
m = importlib.util.module_from_spec(importlib.util.spec_from_loader("rasa", loader))
sys.dont_write_bytecode = True
loader.exec_module(m)
m.KNOWN_TEMPLATE_COPIES["promote"] = {m.skill_hash(t + "/content/skills/promote"): "test"}
m.KNOWN_TEMPLATE_COPIES["seed/rasa-deployment.md.template"] = {m.file_hash(t + "/seed/rasa-deployment.md.template"): "test"}
import os, json
m.adopt(t, ["--apply"])
assert not os.path.exists(t + "/content/skills/promote"), "known template skill not deleted"
assert os.path.exists(t + "/content/skills/codify/SKILL.md"), "fork edit was deleted"
assert not os.path.exists(t + "/seed/rasa-deployment.md.template"), "known legacy seed not deleted"
mf = json.load(open(t + "/rasa.json"))
assert not mf["element"]["files"] and not mf["seed"]["files"], "entries not unregistered"
P
echo "OK known-template"
