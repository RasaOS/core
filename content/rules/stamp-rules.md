# Stamp rules

How documents become machine-readable. Read this before creating a document
another skill or script will read, or a new kind of record.

A **stamp** is YAML frontmatter at the top of a markdown file: the part
scripts parse. The body below is for people. A **stamp model** is a JSON file
that declares a record kind: its fields, where its records live, and its
template. `rasa check` validates every record against its model.

## Models

- **Where:** core ships `.rasa/stamps/` (`decision`, `handoff`); project models
  go in `.rasa/local/stamps/<model>.json`; Element models in `content/stamps/`.
- **Make one:** `.rasa/bin/rasa new stamp <model>`, then edit fields and
  `location`.
- **Shape:** `name`, `description`, `location` (a glob like
  `docs/decisions/*.md`), `template`, `fields`. Each field has `type`
  (`string`, `date`, `enum` + `values`, `list`, `bool`), `required`, and
  optionally `default`.

## Records

- **Make one:** `.rasa/bin/rasa new record <model> <name>`. It fills `name`,
  `kind`, today's date and defaults, and places the file per `location`.
- **Every stamp has** `name` (kebab-case, equals the filename), `kind`
  (the model), and a date (`created`).

## Conventions

- **snake_case** field names; lowercase; booleans `is_<thing>`.
- **Dates** `YYYY-MM-DD` (or `YYYY-MM-DD HH:MM`), never epoch numbers.
- **Cross-references by `name`**, never by path.
- **Evolution:** adding an optional field is free; removing or renaming a
  field, renaming a `kind`, or changing a type is breaking. Record it (a
  `decision`, or the Element CHANGELOG) and update existing records in the
  same change.
