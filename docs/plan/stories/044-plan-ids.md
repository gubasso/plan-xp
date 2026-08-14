# 044 — `plan ids`

## Goal

A caller asks the program which ids the record holds and receives them one per line, so a completion,
a script, or an agent stops globbing a directory and every consumer of the id list reads the same
answer.

## Example

```console
$ plan ids
plan-epics-3f19
the-render-toolkit-9f02
the-record-library-answers-eligibility-and-order-4c1a
an-epic-resolves-to-its-execution-plan-7b04
Q-how-does-plan-flow-report-on-a-shallow-clone-1d55
```

Today the only way to enumerate them is to list two directories and parse five lane files, which is a
second implementation of a question the record library already answers.

## Core

One stream, because one id names one thing. Entry ids, epic ids, and question ids share a namespace,
so a verb that split them would invite a caller to reconstruct the union and get it wrong.

A view never gates. A record the linter would reject still yields the ids it could read, because a
verb that exited non-zero on content would be a second gate wearing a reader's name.

## In scope

- One command file, which is the whole act of adding a verb: the help listing and the completion both
  derive the verb set from the filesystem.
- Entry ids from all five lanes in record order, then epic ids from the documents, then question ids.
- An empty record prints nothing and exits zero, matching the verb that answers what to start.
- The decision, stated in the story rather than left as an omission, that this verb ships no machine
  format: one id per line is already parseable, which is the same reasoning that left `plan next`
  without a flag.

## Out of scope

- A filter flag. A caller that wants only epics is asking a different question, and the epic verbs
  answer it.
- Structure per id — lane, type, points, path. That is what the epic verb's machine format carries,
  and a second emitter of it is the duplication the record library exists to prevent.
- Sorting, alignment, or a header. The record's own order is the order.
- Any judgment about whether an id is well formed. That is the linter's, and this verb reports what
  it read.

## Governed by

- `docs/explanation/command-surface.md` — one entry point, source-on-dispatch, and how a verb resolves
  its zone.
- `docs/plan/stories/031-the-record-library-answers-eligibility-and-order.md` — the library this verb
  reads through rather than around.
- `docs/decisions/ADR-0027-a-machine-format-is-a-flag-on-the-verbs-that-have-structure.md` — the
  reasoning that decides this verb ships no flag.
- `docs/decisions/ADR-0008-the-plan-program-exposes-one-command.md` — the surface a new verb joins.
- `docs/reference/diagnostics.md` — the exit codes a verb may use, and what a view may not do with
  them.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list.
- `docs/reference/diagnostics.md` — the modes table.
- `man/plan.1.scd` — the synopsis and a command entry.

## Acceptance

- Every entry id in the record is named — `plan_cli::ids_names_every_entry`.
- Epic ids and question ids are in the same stream — `plan_cli::ids_names_the_epics_too`.
- The output is one id per line with no header and no alignment — `plan_cli::ids_is_one_per_line`.
- A record the linter would reject still yields its ids at exit zero — `plan_cli::ids_never_gates`.
- The verb appears in the help listing, proving the set is still derived —
  `plan_cli::the_help_carries_ids`.

## Tasks

- [ ] Add the command file and its one public function.
- [ ] Read the three id sources through the record library.
- [ ] Write the cases, including the one that proves a view never gates.
- [ ] Add the manual page entry and the command-surface line.

## Rabbit holes

- Adding a machine format because every other verb is getting one — escape: `ADR-0027` says the flag
  lands where a verb has structure to lose, and a list of strings has none.
- Sorting the output because it looks unordered — escape: record order is an answer; alphabetical is
  a different one nobody asked for.
- Making the verb fail on a record with a duplicate id — escape: it reports what it read and the
  linter reports the duplicate.

## Done when

`plan ids` answers from this project's record and from the worked example, a caller can pipe it
without parsing, and no consumer in this repository enumerates ids any other way.

## Revisions

None.
