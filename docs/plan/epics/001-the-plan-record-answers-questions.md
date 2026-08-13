# 001 — The Plan Record Answers Questions Without Being Read by Hand

## Goal

A human or an agent asks what is going on and what is next, and the record answers, without opening
five YAML files and cross-referencing story titles by eye.

## Example

Today `check-plan` is the only reader, so it can say the record is coherent and nothing else. At the
end state the same record answers the questions it already contains the data for.

```console
$ plan next
003  Share the Record Parser  1pt  docs/plan/stories/003-share-the-record-parser.md

$ plan graph --unblocks 003
closing 003 makes eligible: 004

$ plan velocity
2026-07-06..2026-07-19   4 pts
2026-07-20..2026-08-02   5 pts
2026-08-03..2026-08-16   2 pts (partial)
```

## Core

One entry point over one parser, resolving one plan directory. Every view is a read, exactly one verb
writes the record — `fix`, and only rank order inside a lane file — nothing stores derived state, and
`validate` is the only verb that gates.

## Out of scope

- A second plan store. Boards, graphs, and rollups are rendered on demand and never committed.
- A back-index of epic membership. Membership runs from the entry to the document and is found by
  searching the lane files.
- A second write path. `fix` repairs rank order and nothing else, no view invokes it, and no member
  of this epic creates a file inside a plan zone.
- A second rendering target. The terminal is the only one, and no writer emits a data format, because
  the record already is one.
- A second way to name the zone. The config declares it, the argument overrides it, and a flag or an
  environment variable would be a third.
- A composite view that computes. The dashboard calls the verbs that own its panels, so a number has
  exactly one implementation.
- Changing the record format. These verbs read what the record already specifies.

## Governed by

- `docs/explanation/plan-record.md` — lanes, eligibility, and the two ranking rules that make the
  topmost `todo` entry a head read rather than a search.
- `docs/explanation/validation.md` — the schema-and-linter split, the three diagnostic classes, and
  the writer's four guarantees.
- `docs/explanation/command-surface.md` — one command, verbs, source-on-dispatch, and the boundary
  this end state removes.
- `docs/explanation/stories-and-estimation.md` — velocity counts `done` only; `cut` delivers nothing
  and `reshaped` counts through its successor.
- `docs/decisions/ADR-0008-the-plan-program-exposes-one-command.md` — every capability is a verb, and
  the reduction of `bin/` happens when the last one lands.
- `docs/decisions/ADR-0018-the-project-config-declares-the-plan-directory.md` — the root file every
  verb resolves against, and the one key that names the zone.
- `docs/decisions/ADR-0019-the-plan-directory-is-discovered.md` — the upward walk, the argument as an
  override, and which failure is a usage error.
- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — the writer already exists and is
  bounded; this end state renames the way it is reached and changes none of its properties.
- `docs/decisions/ADR-0012-a-program-may-declare-optional-runtime-dependencies.md` — a panel may
  reach for a tool the base runtime cannot match, and never requires it.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list stops naming an unimplemented set.
- `docs/reference/diagnostics.md` — the modes table names verbs rather than two programs.

## Done when

Each of `validate`, `next`, `board`, `epics`, `graph`, `velocity`, `flow`, `doctor`, and `fix` runs
from one entry point with no argument against this project's own record, and by naming a directory
against the worked example, every view exits zero on an empty lane, `fix` is the only verb that
writes, and every panel is legible with the optional tools absent and the escapes stripped.

## Revisions

- 2026-08-13: the write no-go and the Core sentence were scoped to this epic's members when epic 021
  opened, so a verb that creates a zone is not read as a contradiction of a rule about reading one.
- 2026-08-13: the data-format and second-store no-gos were scoped to this epic's members when epic
  029 opened, so a verb that emits a parseable plan or caches one outside the project is not read as
  a contradiction of a rule about what these views commit.
