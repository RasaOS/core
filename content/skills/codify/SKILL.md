---
name: codify
description: Capture a rule that emerged in the conversation ("from now on do X", "we just decided Y") where every future session will see it — the project's AGENTS.md for a short standing rule, a .rasa/local/rules/<topic>-rules.md file for a topic, or an Element's content/rules/ when it should reach every project. Confirms exact wording and scope, attaches a one-line why, and suggests a script or hook when the rule is mechanical enough to enforce rather than remember. Writes files; never commits. Triggered by "/codify", "from now on…", "make this a rule", "always do X here", "we just decided this — write it down".
---

# /codify — Make a rule survive the session

A rule that lives only in a transcript is gone next session. Put it where
every agent, in every runtime, reads it, worded exactly as agreed, with the
reason attached.

**Script split:** partial. `.rasa/bin/rasa new rule` creates a new rule file
in the right place; this skill handles wording, scope and placement.

## Behavior contract

- **Wording first, writing second.** The user agrees on the exact text before
  any file changes.
- **Pick the narrowest home that works:**
  - one-line standing rule for this project → a section of `AGENTS.md`
    (not `CLAUDE.md`, which only Claude reads);
  - several related rules → `.rasa/local/rules/<topic>-rules.md` (new file via
    `.rasa/bin/rasa new rule <topic>`), with a one-line pointer from `AGENTS.md`;
  - every project should follow it → the owning Element's `content/rules/`,
    shipped through `/promote`. Needs explicit consent, because it propagates.
- **Prefer enforcement over memory.** If the rule is mechanical (a format, a
  forbidden path, a check before commit), say so and offer a script
  (`rasa new script`) or a hook (`rasa new hook`) in addition to the text.
- **Always attach the why.** One line on the situation that produced it.
- **One rule per run.** Each is its own decision.
- **Never auto-commit.**

## Process

1. Restate the rule in one or two sentences; get agreement on the wording.
2. Propose the home (above) and, if it's mechanical, the script or hook that
   would enforce it. Confirm.
3. Read the target; find the right section, or create the file with
   `.rasa/bin/rasa new rule <topic>`.
4. Show the diff: the rule plus its why. Apply on approval.
5. Run `.rasa/bin/rasa check`. Leave everything uncommitted.

## What NOT to do

- Don't write a rule the user hasn't agreed to word for word.
- Don't put a rule for all agents in `CLAUDE.md`.
- Don't promote to Element scope without explicit consent.
- Don't drop the rationale. Don't auto-commit.

## Done when

The rule is in its agreed wording, in the narrowest home every runtime reads,
with its why; any enforcing script or hook was offered; `rasa check` passes.
