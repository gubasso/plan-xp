# 022 — A Lane Change Is a Recorded Event

## Goal

Moving an entry between lanes is an act the program performs and records, so the flow measures read a
fact the record holds rather than a fact a commit might have happened to witness.

## Example

Today a lane move is a hand edit of two files, and the moment it happened survives only if somebody
committed at exactly that granularity.

```console
$ plan move 013 --to doing
docs/plan/lanes/todo.yml     -1 entry
docs/plan/lanes/doing.yml    +1 entry
docs/plan/journal/013.tsv    +1 event  todo -> doing
docs/plan/lanes/todo.yml     reordered 1 entry
[develop 4f2a1c8] docs(plan): move 013 plan-flow from todo to doing

$ plan move 013 --to closed --outcome done
docs/plan/lanes/review.yml   -1 entry
docs/plan/lanes/closed.yml   +1 entry
docs/plan/journal/013.tsv    +1 event  review -> closed
[develop 9b31e0d] docs(plan): close 013 plan-flow as done

$ plan flow
id   age    dwell   rework
013  4d3h   31h     1
```

The three measures come out of the journal the two moves wrote. A squash merge, a rebase, or a
`--depth 1` clone changes none of them.

## Core

The event is the source and git is a witness. A transition time is stated by the record, so a check
that git cannot corroborate is a weaker check rather than a wrong number.

The lane files stay authoritative for current state and stay the reviewable diff. The journal is
authoritative for transitions. A gate holds the two in agreement, which is what makes the pair one
record rather than two stores.

## Out of scope

- Deriving any measure from commit metadata. A squash merge collapses four transitions into one diff,
  a rebase reassigns every committer date, and a shallow clone has neither. None of the three is
  detectable from the result, so a number derived that way is wrong and looks right.
- A per-user store, under XDG or anywhere else. A contributor who clones the project would not
  receive it, CI could not reproduce a measurement, and two people would hold different histories of
  one project.
- Demoting the lane files to a derived projection. The two-file diff a reviewer can read is what
  ADR-0002 bought, and replaying a log to learn what is in `doing` would spend it.
- A transition field on the lane entry. A scalar cannot hold a repeated `doing` to `review` round
  trip, and an array of them is an event log embedded in a block that relocates on every move.
- Proving that the CLI was used. No tool can prove which bytes a person or an agent wrote. The
  enforceable claim is the invariant, and this end state enforces that instead.
- A transition the tool chooses. `move` executes a destination the caller named; ADR-0004's rule that
  the machine never decides lane membership is unchanged.
- Recording who performed a transition. Each field lands with a reason to read it, and no measure
  here needs one.

## Governed by

- `docs/decisions/ADR-0002-the-plan-record-is-lane-files.md` — the second-store argument this end
  state is bounded by, and why it applies to `status` and `priority` and not to a fact no file holds.
- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — the writer's four guarantees, the
  rule that no hook invokes it, and the line about lane membership a new verb must not cross.
- `docs/decisions/ADR-0016-the-repository-is-self-contained.md` — the clean-clone test that decides
  where the journal may live.
- `docs/explanation/plan-record.md` — the unresolved item naming the three measures, and the rule
  that nothing derived is stored.
- `docs/explanation/validation.md` — the schema-and-linter split, the three diagnostic classes, and
  the dependency-free parsing budget any new format has to fit inside.
- `docs/explanation/command-surface.md` — one entry point, source-on-dispatch, and where a verb
  resolves its zone.
- `docs/explanation/host-integration.md` — the one assumption plan-xp makes about a host, which is
  what forbids requiring a git workflow of an adopting project.

## Amends

- `docs/plan/charter.md` — the second-store no-go names the record and the filesystem; repository
  history is not a store this method may lean on.
- `docs/explanation/plan-record.md` — transitions become a fact the record holds, and the unresolved
  item saying no verb reads history is answered rather than restated.
- `docs/explanation/validation.md` — the linter gains a whole-record invariant spanning the lane
  files and the journal.
- `docs/explanation/command-surface.md` — the program gains a second verb that writes the record.
- `docs/reference/diagnostics.md` — the modes table, and the new failure class.

## Done when

`plan move` is the way an entry changes lane in this project and in a scaffolded one; no transition
the record permits is left to a hand edit; two writers at once both leave their event behind; every
open entry that moved under it has a journal whose last event names the lane it sits in; the linter
fails a record where those disagree and says which side is wrong; `plan flow` reports age, dwell, and
rework from the journal alone in a `--depth 1` clone; and the reasoning, the alternatives, and the
outside evidence behind all of it are readable in this repository with no network.

## Revisions

- 2026-08-14: the operations that are not lane moves were pulled into this end state when `move`
  refused to reopen a closed entry and no document said whether that was unsupported or forbidden. A
  verb that performs transitions owes a reader the boundary of what it will not do.
- 2026-08-14: the obligation became coverage rather than description. A record whose transitions are
  performed by a verb cannot leave one of them to a hand edit, so reopening and deletion are stories
  here rather than rows in a table of answers. Surveying the space also found a lost update between
  two concurrent writers, which belongs to the same claim.
