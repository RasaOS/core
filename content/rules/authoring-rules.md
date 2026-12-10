# Authoring rules

How any piece of a brain gets made: skill, script, rule, agent, stamp model,
record, hook, flow, function. Read this before adding or reshaping one. The template is the
contract; `rasa check` enforces it.

## The lifecycle

1. **Look before you make.** Is there a skill, rule or model that already
   does this? Extending beats duplicating. Say so if it does.
2. **Scaffold, don't freehand.** `.rasa/bin/rasa new <kind> <name>` copies the
   template to the right home (`structure-rules.md`).
3. **Split plumbing from judgment.** Anything with one right answer (paths,
   names, dates, file moves, validation, state changes) goes in a script
   (`rasa new script <skill>`). The agent keeps synthesis and prose.
   See `script-rules.md`.
4. **Stamp what scripts must read.** A document other tools parse gets a stamp
   (YAML frontmatter) defined by a model. See `stamp-rules.md`.
5. **Automate what must happen every time.** Mechanics anyone should trigger
   with no AI become a function (`function-rules.md`). If a step must run on every
   session, commit, or tool call, it's a hook, not an instruction someone has
   to remember. See `hook-rules.md`.
6. **Chain what has an order.** When several skills must run in sequence
   with gates between them, that's a flow, not prose in a skill. See
   `flow-rules.md`.
7. **Fill every TODO.** A trigger surface (skill or agent `description`, rule
   H1) still reading TODO fails the check. Never invent a behavior the user
   didn't describe; leave a TODO and ask.
8. **Check.** `.rasa/bin/rasa check` passes. In an Element repo it also runs
   `bin/check-manifest`.
9. **Record.** In a project: a decision worth keeping is a `decision` record
   (`rasa new record decision <name>`). In an Element: a CHANGELOG entry and a
   version bump.

## Why enforced

- **Predictability is the product.** Any agent opening any RasaOS project can
  trust where things are and what shape they have.
- **Drift is caught by a script, not a reviewer.** Conventions decay one small
  deviation at a time; a check fails loudly on the first one.
- **It travels.** The same templates, rules and checks reach every project
  through `rasa.core`, for every agent runtime.

## Boundaries

- **Structure is checked; substance is judged.** `rasa check` validates shape,
  not quality.
- **Required sections are a floor.** Add what the artifact needs.
- **Ask before scaffolding** when the purpose, triggers or consent model are
  unclear. A skill nobody can describe isn't ready.
