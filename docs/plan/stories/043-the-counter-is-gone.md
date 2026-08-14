# 043 — The Counter Is Gone

## Goal

The migration window closes: the schema takes one id shape, the `slug` field is deleted rather than
deprecated, and the linter's transitional branch goes with it, so a record written with a counter is
a defect the gate names instead of a shape the tooling quietly still accepts.

## Example

```console
$ plan validate /tmp/zone
plan: /tmp/zone/lanes/todo.yml:9: id '007' is not a name and four hex
plan: /tmp/zone/lanes/todo.yml:10: unknown field 'slug'
plan: 2 failures
```

Today both of those pass, because the window story 040 opened is still open.

## Core

A deprecated shape a tool still accepts is a shape that never leaves. The field is removed from the
schema rather than marked optional, and `additionalProperties: false` turns the next stale `slug:`
into a reported typo without a single line of linter code.

Nothing that remains explains what used to be true. The window is closed, so the sentences that
described it go with it.

## In scope

- The id definition narrows to the single grammar.
- `slug` is removed from the schema's properties entirely.
- The `slug:` lines are deleted from all three corpora — this project's record, the worked example,
  and the payload's lane files.
- The linter's counter branch and its transitional messages are deleted.
- Every sentence in the documentation that described the window is removed.

## Out of scope

- Any rename. Every record already carries its new name from story 041.
- The decision records. They are frozen, and `ADR-0033` describes a window that has now closed, which
  is exactly what a decision record is for.
- Keeping a case that proves a counter is still accepted. That case is deleted here rather than
  inverted and kept, because a test that documents a shape nobody may write is archaeology.

## Governed by

- `docs/decisions/ADR-0033-the-record-widens-its-grammar-before-it-narrows-it.md` — the window's
  bound, which this story is the closing half of.
- `docs/decisions/ADR-0031-a-plan-entry-is-named-by-its-filename-stem.md` — the grammar that remains,
  and the reason `slug` is a second store of the filename.
- `docs/explanation/validation.md` — what the schema owns, which is why removing a property is enough.
- `AGENTS.md` — the rule that no document narrates its own history, which is why the window's
  description leaves with the window.

## Amends

- `share/schema/plan-lane.schema.json` — one id shape, and no `slug` property.
- `docs/explanation/validation.md` — the window sentences go.
- `docs/reference/lane-entry.md` — the field table loses a row.
- `docs/reference/diagnostics.md` — the transitional diagnostics go.

## Acceptance

- A three-digit id is now a reported defect — `check_plan_content::a_counter_is_now_a_defect`.
- A stale `slug:` is reported as an unknown field — `check_plan_content::slug_is_an_unknown_field`.
- The shipped schema takes exactly one shape — `plan_validate::the_shipped_schema_takes_one_shape`.
- The scan still keeps the summary and the other derived facts, proving none of them depended on
  `slug` — `record::summary_is_kept`.
- All three corpora still validate — the `plan-linter-self`, `plan-linter-example`, and
  `plan-lane-files` hooks.

## Tasks

- [ ] Narrow the id definition and remove the `slug` property.
- [ ] Delete the `slug:` lines from the three corpora.
- [ ] Delete the linter's counter branch and its messages.
- [ ] Delete the window's description from the documentation.
- [ ] Replace the window case with its inverse and delete the old one.

## Rabbit holes

- Marking `slug` deprecated in the description instead of removing it — escape: a property the schema
  still names is a property somebody will write.
- Keeping the counter branch behind an environment variable for a migration path — escape: the window
  was the migration path and it is closed.
- Leaving a sentence explaining that ids used to be three digits — escape: the decision record holds
  that, and no other document may.

## Done when

One id grammar ships, `slug` is not a field, a record written the old way fails the gate with a
message that names the shape rather than the history, and no document in this repository describes
what an id used to look like.

## Revisions

None.
