# 004 — `plan next` and `plan validate`

## Goal

An agent asks what to start and gets one parseable line; a contributor asks whether the record is
coherent and gets the linter's verdict, through the same entry point.

## Example

`next` is the verb an agent calls first, so its output is parseable without a flag.

```console
$ plan next docs/plan
003  Share the Record Parser  1pt  docs/plan/stories/003-share-the-record-parser.md

$ plan next docs/plan          # both lanes empty
$ echo $?
0

$ plan validate docs/plan
ok: 14 stories, 2 epics, 2 open questions
schemas: skipped — check-jsonschema not on PATH
```

Today neither verb exists, and answering the first means opening `doing.yml`, then `todo.yml`, then a
story file for its title.

## Core

The verb frame: `plan <verb> <plan-dir>`, the three exit codes already documented, and a view that
never gates. Whatever 003 decides about the parser, both verbs read the record through one code path.

## In scope

- The frame in `lib/core.sh` and `lib/loader.sh`, which today dispatch two verbs that read nothing.
- `next` reads the topmost entry of `doing.yml`, else of `todo.yml`, prints id, title, points, and
  story path, and prints nothing at exit 0 when both are empty.
- Titles come from the story's H1, because the record deliberately holds none.
- `validate` runs the linter's checks, adds the schema checks when `check-jsonschema` is present, and
  says so when it is not rather than silently skipping.
- Whether `check-plan` becomes a sourced library or a program the frame invokes is 003's answer, and
  is invisible from outside either way.

## Out of scope

- Every other verb, including the writer.
- Resolving the plan directory from anywhere but the argument. That is 017, and it needs the config
  005 relocates; until then every verb is given its directory.
- Any output flag or format switch. One format, parseable.
- Writing anywhere. No verb creates a file in this story.
- Removing `check-plan` from `bin/`. That is 016, and doing it here would strand the repair.

## Governed by

- `docs/explanation/plan-record.md` — R1 and R2 make the topmost `todo` entry eligible by
  construction, so `next` is a head read and never a search.
- `docs/explanation/validation.md` — the schema-and-linter split `validate` wraps, and the three
  diagnostic classes it must not flatten.
- `docs/explanation/command-surface.md` — the frame this story fills in, and why the reduction of
  `bin/` waits for 016.
- `docs/reference/story-headings.md` — every entry has exactly one story file whose H1 is the title.
- `docs/plan/stories/003-share-the-record-parser/measurement.md` — the extractable surface, the
  recommendation to extract, and the one interface decision it hands to this story.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list, and the boundary paragraph.
- `docs/reference/diagnostics.md` — `validate` joins the modes table, and reporting a skipped schema
  check becomes a documented behaviour.
- `man/plan.1.scd` — two verbs leave the unimplemented list.
- `completions/plan.bash` — the plan-directory argument completes as a directory.

## Acceptance

- `next` prints the topmost `doing` entry when that lane is occupied — `plan_next::prefers_doing`.
- `next` falls back to the topmost `todo` entry — `plan_next::falls_back_to_todo`.
- `next` prints nothing and exits 0 on two empty lanes — `plan_next::empty_is_zero`.
- `validate` exits 1 on a record the linter rejects — `plan_validate::propagates_failure`.
- `validate` reports a skipped schema check rather than passing silently —
  `plan_validate::reports_missing_checker`.
- `plan help` lists both, and neither appears in the unimplemented set — `plan_cli::help_matches_build`.

## Tasks

- [ ] Apply the parser decision from 003.
- [ ] Implement the frame and both verbs.
- [ ] Write the bats cases.
- [ ] Move both verbs out of the unimplemented list in help and in the man page.

## Rabbit holes

- Making `next` pretty — escape: an agent parses it; alignment is the only concession.
- Reimplementing validation inside `plan` — escape: `check-plan` owns it and is the proven artifact.
- Searching `todo.yml` for the first eligible entry — escape: R1 guarantees the head, and a search
  would hide a record that violates it.

## Done when

An agent can call `plan next` as its first action against this project's own record and against the
worked example, and `validate` distinguishes a failure from a skipped check.

## Revisions

None.
