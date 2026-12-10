---
name: flow
description: Run, resume, list or inspect a flow — an ordered set of steps (usually skills) with a gate on each, defined in a FLOW.md. Starts a run, walks the agent through each step by invoking its skill, closes the step with evidence through rasa flow done, and stops at approval gates for a person. Triggered by "/flow", "/flow <name>", "run the <name> flow", "what flows are there", "where are we in the flow", "resume the flow".
---

# /flow — Run a flow step by step

Load a flow, then follow it: one step at a time, in order, with evidence. The
`rasa flow` commands hold the state and refuse out-of-order or evidence-free
steps; this skill does the work of each step and decides nothing about order
on its own (`.rasa/rules/flow-rules.md`).

**Script split:** full for state, partial overall. `.rasa/bin/rasa flow` owns
the run record and every gate; this skill does each step's work.

## Behavior contract

- **State lives in the run, not in memory.** Always start from
  `.rasa/bin/rasa flow status`. Resume an active run rather than starting a
  duplicate.
- **One step at a time.** Read the step (`rasa flow show <flow>`), run its
  skill, then close it with
  `.rasa/bin/rasa flow done <run> <step> --evidence "<path / PR / result line>"`.
- **Respect refusals.** If the CLI refuses (exit 3), surface its message
  verbatim and do what it says. Use `--override "<why>"` only when the user
  explicitly decides to, and quote their reason.
- **Approval steps stop.** Ask the person; close with `--approved-by <name>`
  only after they actually approve.
- **Skips need a reason** and only apply to optional steps unless the user
  overrides.
- **Never auto-commit**, unless a step's own skill says otherwise.

## Process

1. No argument: `rasa flow status` (active runs) and `rasa flow list`. Offer
   to resume or start one.
2. `/flow <name>`: if a run of it is active, resume it. Otherwise agree a slug
   with the user and run `rasa flow start <name> <slug>`.
3. For the next allowed step: show its "done when", invoke its skill (or do the
   manual work), and gather the evidence.
4. Close it with `rasa flow done …`. If refused, fix what it says and retry.
5. Repeat until the CLI prints `complete`, or the user pauses. On pause, say
   which step is next and how to resume (`/flow <name>`).

## What NOT to do

- Don't skip ahead, reorder steps, or close a step without its evidence.
- Don't edit a run file by hand.
- Don't fill `--approved-by` without a person's actual approval.
- Don't start a second run of a flow that already has an active one, unless
  the user asks for a separate run.

## Done when

The run's status is `complete` (or `abandoned` with a reason, or paused with
the next step stated), and every closed step has evidence in the run log.
