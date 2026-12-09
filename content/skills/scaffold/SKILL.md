---
name: scaffold
description: Create new brain structure the RasaOS way — a skill, a script for a skill, a rule, a stamp model, a stamped record, a hook, a subagent, or a template — via .rasa/bin/rasa new, so every artifact lands in the right folder, from the right template, registered for every agent runtime, and passing rasa check. Asks the design questions first, never invents behavior. Writes files; never commits. Triggered by "/scaffold", "make a new skill", "turn this into a skill", "add a script for this", "add a hook that…", "we need a record for…", "create a template for…".
---

# /scaffold — Grow the brain with the right shape

Turn a need into a correctly shaped artifact. The `rasa` CLI owns placement,
naming, templates and registration; this skill owns the design questions and
filling the substance (`.rasa/rules/authoring-rules.md`).

**Script split:** partial. `.rasa/bin/rasa new` and `rasa check` do all the
plumbing; this skill decides what to build and writes the prose.

## Behavior contract

- **Check for an existing home first.** If an existing skill, rule or model
  should be extended instead, say so and stop unless the user still wants a new one.
- **Ask what's missing, nothing more:**
  - *skill:* name (kebab-case), one-sentence purpose, 3–5 trigger phrases,
    consent model (reports / writes files / edits source), script split
    (none / partial / full).
  - *rule:* topic, the rules, and the reason for each.
  - *stamp model:* what the record is, its fields, where records live.
  - *hook:* the event, what must happen, and whether it gates (may block) or informs.
- **Always use the CLI.** `.rasa/bin/rasa new <kind> …`. Never create the files
  by hand, and never pick a folder yourself.
- **Fill substance from the user's answers only.** Anything they haven't
  decided stays an explicit `TODO`.
- **Hooks change what runs on people's machines.** Confirm before registering one.
- **Never auto-commit.**

## Process

1. Restate the need in one line; name the artifact kind (use the table in
   `.rasa/BRAIN.md`). Point out an existing artifact that fits, if any.
2. Ask the questions for that kind. Stop until answered.
3. Run `.rasa/bin/rasa new <kind> <name> [flags]` (`--script` when the split is
   partial or full). Report the paths it printed.
4. Fill the template from the answers: frontmatter description with the
   trigger phrases first, behavior contract, process, what not to do, done
   when. For a script, implement the subcommands and keep judgment out.
5. Project skills: edit `.agents/skills/<name>/`, then `.rasa/bin/rasa mirror`.
6. Run `.rasa/bin/rasa check`; fix until it passes. Show the result.
7. Summarize what was created, where, and any TODOs left for the user.

## What NOT to do

- Don't create files outside `rasa new`, or invent new top-level folders.
- Don't write a behavior contract the user didn't describe.
- Don't put plumbing in prose when it has one right answer; script it.
- Don't leave `.claude/skills` and `.agents/skills` out of sync.
- Don't install hooks without a yes.

## Done when

The artifact exists where `rasa new` put it, its template is filled from the
user's answers (with explicit TODOs for anything undecided), every runtime has
it, and `.rasa/bin/rasa check` passes.
