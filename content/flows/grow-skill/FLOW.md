---
name: grow-skill
description: Take a repeatable procedure from idea to a checked, recorded skill — agree the design, scaffold it, script the deterministic parts, pass rasa check, and record the decision. Run when a conversation turns up something worth doing the same way every time — "/flow grow-skill", "make this a skill properly", "turn this procedure into a skill".
---

# grow-skill flow

Turns a procedure into a skill every runtime can call, the RasaOS way. Complete
means the skill exists for every agent runtime, passes `rasa check`, and the
reasoning behind it is on record.

## Steps

### 1. design
- needs: none
- done when: the user agreed the name, one-sentence purpose, trigger phrases, consent model and script split
- evidence: required

Ask, don't assume. If an existing skill should be extended instead, say so;
abandon the run if the user agrees.

### 2. scaffold
- skill: /scaffold
- done when: `rasa new skill` created it and every section is filled from the design
- evidence: required

### 3. script
- needs: scaffold
- done when: every deterministic step lives in the skill's script and each path (success, error, refusal) was run
- evidence: required
- optional: true

Skip, with a reason, when the design said the script split is "none".

### 4. check
- needs: scaffold
- done when: `.rasa/bin/rasa check` passes
- evidence: required

Evidence is the `OK rasa check` line.

### 5. record
- needs: check
- done when: a `decision` record explains why this skill exists and what it replaced
- evidence: optional
- optional: true
