# 024 — The Transition Journal

## Goal

A lane transition has a written form the record can hold and the linter can read without gaining a
dependency.

## Example

One entry's journal, after four moves and a close:

```text
2026-08-13T09:00:00Z	todo	doing
2026-08-14T10:00:00Z	doing	review
2026-08-14T16:00:00Z	review	doing
2026-08-15T11:00:00Z	doing	review
2026-08-16T12:00:00Z	review	closed
```

```console
$ plan validate
docs/plan/journal/013.tsv:3  warning  event precedes the event above it
docs/plan/journal/017.tsv:1  failure  unknown lane 'progress'
```

Today nothing on disk can say when an entry entered a lane.

## Core

Three tab-separated fields on one line: the instant, the lane left, the lane entered. The entry id is
the filename, so it is never written twice, for the same reason an entry carries no `status`.

The format is readable by `awk -F'\t'` and nothing else, which keeps the linter inside the
dependency budget `docs/explanation/validation.md` sets and keeps the journal legible in a diff.

## In scope

- The format: `<at>\t<from>\t<to>`, one event per line, appended. `at` is RFC 3339 in UTC with a `Z`
  suffix and second precision, so lexical order is chronological order and a sort needs no parsing.
  `from` and `to` are lane names.
- The location: `<plan_dir>/journal/<id>.tsv`, one file per entry, created on that entry's first
  transition and never deleted. An entry that never moved has no file, which is the honest
  representation of an entry that has no transitions.
- `lib/record.sh` gains the journal read, so the linter and every verb see one parse. The scan
  reports through the sink the caller already supplies, so a gate reads a malformed line as a failure
  and a view reads it as a note.
- The checks that are local to one journal: an unparsable line, an unknown lane, a timestamp that is
  not the canonical form, a non-monotonic pair, an event dated in the future, and a file whose id has
  no entry in any lane.
- The one check that spans the lane files and the journal: the last event's `to` is the lane the
  entry sits in. It lands here as a warning and is promoted to a failure by 027, because a record
  written before the journal existed has to be able to pass while the writer is being built.
- `docs/reference/transition-journal.md` — the format, field by field, as `docs/reference/lane-entry.md`
  does for an entry.
- `docs/explanation/transition-journal.md` — why the format is shaped this way, and the outside
  evidence: Fossil replays ticket change artifacts in the order of the timestamp each artifact
  carries rather than in check-in order, and states plainly that this only works if the machine
  clocks are close to reality; git-bug puts `Time()` on its operation interface so an operation
  carries its own instant; GitHub keeps timeline events as a resource separate from the issue, each
  with its own `created_at`; towncrier rejects reading git history and rejects one shared append file
  in the same sentence. Citations beside each claim, as further reading:
  `https://fossil-scm.org/home/doc/tip/www/bugtheory.wiki`, `https://github.com/git-bug/git-bug`,
  `https://docs.github.com/en/rest/issues/timeline`, and `https://github.com/twisted/towncrier`.
- The glossary entries for `transition event` and `transition journal`, pointing at the pages that
  own their rules.

## Out of scope

- A JSON Schema for the journal. The linter would need a JSON parser to read what the schema
  validated, and that is the dependency the narrow YAML subset exists to avoid. The cost is that an
  editor gets no instant feedback on a journal line, and that cost is named on the subsystem page
  rather than absorbed silently.
- Writing an event. That is 025, and a format that lands with its only writer cannot be judged apart
  from it.
- A field for who performed the transition, or for a reason. Each lands with a measure that reads it,
  and none of the three has one.
- Backfilling this project's closed entries. An invented instant is a number that is wrong and looks
  right; 027 states what an entry with no journal means instead.
- Reading the journal for a measure. That is 013.

## Governed by

- `docs/decisions/ADR-0024-a-transition-journal-is-one-stream-per-entry.md` — the shape this story
  implements, and the merge arithmetic behind it.
- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — why the instant is stated
  rather than derived, which is what makes a monotonicity check meaningful.
- `docs/explanation/validation.md` — the schema-and-linter split, the three diagnostic classes, and
  the dependency budget this format has to fit inside.
- `docs/explanation/command-surface.md` — `record.sh` is the one reader, and its sink convention.
- `docs/reference/lane-entry.md` — the reference page shape this story's reference page follows.
- `docs/reference/diagnostics.md` — the exit codes, and which class a new check belongs to.

## Amends

- `docs/reference/transition-journal.md` — new: the format, field by field.
- `docs/explanation/transition-journal.md` — new: why it is shaped this way, carrying the outside
  evidence rather than pointing at it.
- `docs/reference/plan-zone-layout.md` — `journal/` joins the zone, and is created only when an entry
  first moves.
- `docs/reference/diagnostics.md` — the new checks and the class each belongs to.
- `docs/reference/glossary.md` — `transition event` and `transition journal`.
- `docs/explanation/validation.md` — the linter reads a second file kind, and one check now spans the
  lane files and the journal.
- `.pre-commit-config.yaml` — the linter hooks select the journal as well as the lanes.

## Acceptance

- A well-formed journal validates and writes nothing — `plan_journal::accepts_canonical`.
- A line that is not three tab-separated fields fails and names the file and line —
  `plan_journal::malformed_line`.
- A lane name outside the five fails — `plan_journal::unknown_lane`.
- A timestamp that is not RFC 3339 UTC with `Z` fails — `plan_journal::timestamp_form`.
- An event older than the line above it warns and does not gate — `plan_journal::monotonic`.
- An event dated after now fails — `plan_journal::not_in_the_future`.
- A journal whose id matches no entry in any lane fails — `plan_journal::orphan`.
- A last event disagreeing with the entry's lane warns here — `plan_journal::lane_disagreement_warns`.
- An entry with no journal file is accepted — `plan_journal::absent_is_legal`.
- The linter still needs only bash, coreutils, grep, sed, and awk — `plan_cli::no_new_dependency`.

## Tasks

- [ ] Write the journal read in `lib/record.sh`, reporting through the existing sink.
- [ ] Implement the local checks and the one spanning check.
- [ ] Write the reference page and the subsystem page, with the citations.
- [ ] Add the glossary entries and amend the zone layout.
- [ ] Wire the journal into the linter hooks.
- [ ] Write the cases, including a fixture journal for each failure.

## Rabbit holes

- Reaching for a JSON line format because it looks more like data — escape: the linter would need a
  parser it is not allowed to have, and a tab-separated triple is data.
- Storing the id inside the line as well as in the filename — escape: that is the `status` field
  argument, one directory over.
- Accepting a timestamp with an offset other than `Z` — escape: two forms of one instant means every
  comparison parses, and the format exists so that none of them has to.
- Making the lane disagreement a failure here — escape: this project's own record has eight closed
  entries and no journal, so the gate would fail on the commit that introduces it. 027 owns the
  promotion and the rule that makes it survivable.

## Done when

An event has one written form, the linter reads it with the tools it already had, every local defect
is reported with its file and line, and the page explaining why it is shaped this way carries the
outside evidence rather than pointing at it.

## Revisions

None.
