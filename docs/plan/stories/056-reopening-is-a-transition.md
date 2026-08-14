# 056 — Reopening Is a Transition

## Goal

An entry that closed and then needs more work returns to a working lane through the verb, so the one
transition the program refuses stops being the one a person has to perform by hand.

## Example

```console
$ plan move 003 --to todo
docs/plan/lanes/closed.yml   -1 entry
docs/plan/lanes/todo.yml     +1 entry
docs/plan/journal/003.tsv    +1 event  closed -> todo
docs/plan/lanes              ranking repaired
```

Today that invocation exits 2 and says reopening is not a transition this verb performs, which
leaves three hand edits — the block, the terminal fields, and the event — as the only way through.

## Core

The lane entry's `closed` field is a present-tense claim and the journal's closing event is a
historical one. Reopening drops the first and keeps the second, exactly as it drops `outcome`, so
nothing about the close that happened is lost and nothing about the present is left asserting a lane
the entry no longer sits in.

That makes `closed` a lane rather than a terminus. What was append-only about `closed.yml` was a
convention about how entries arrived, not a property the record depends on.

## In scope

- Moving out of `closed` into any lane, with `outcome`, `closed`, and `succeeded_by` removed from the
  block as it travels and a `closed -> <lane>` event appended.
- The work-lane eligibility rule applying to a reopened entry as it applies to any other, so
  reopening into `doing` still needs every prerequisite closed.
- The close-date ordering warning re-read for a lane entries can leave, so a gap left by a departure
  is not reported as a record defect.
- A reopened entry counted as open by the epic arithmetic, which follows from the outcome being gone
  and is asserted rather than assumed.
- The refusal removed from `move`, and the boundary it belonged to stated where the verb is
  described.

## Out of scope

- A `reopen` spelling of the verb. The destination is named by `--to` for every other transition and
  a second way to say one thing is a surface nobody asked for.
- Recovering a closed entry's `outcome` on re-close. The second closure states its own, because the
  outcome of the work that resumed is not the outcome of the work that stopped.
- Any measure over the reopening. Age, dwell, and rework are story 013 and read the journal this
  writes.
- Changing what `cut` and `reshaped` mean. Both are settled and neither is reversed by this.

## Governed by

- `docs/decisions/ADR-0002-the-plan-record-is-lane-files.md` — the file is the lane, which is what
  makes a departure from `closed` a move rather than a field edit.
- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — the caller names the destination and
  the tool never chooses one, which is unchanged by widening what may be named.
- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — why an instant is stated
  rather than derived, and why the closing event stays true after the entry moves.
- `docs/explanation/transition-journal.md` — the invariant an appended event satisfies, and the two
  halves it holds in agreement.
- `docs/explanation/plan-record.md` — what the lanes mean and what a closed entry asserts.

## Amends

- `docs/decisions/ADR-0032-closing-is-not-terminal.md` — new: why a closed entry may return, and what
  the record keeps when it does.
- `libexec/commands/cmd_move.sh` — the refusal goes and the terminal fields are stripped on the way
  out.
- `libexec/plan-lint` — the close-date warning reads a lane entries may leave.
- `docs/explanation/command-surface.md` — what `move` will and will not do, stated where the verb is.
- `docs/reference/diagnostics.md` — the refusal that is gone, and the class the rest belong to.
- `docs/explanation/plan-record.md` — `closed` is a lane and not a terminus.
- `share/init/AGENTS.md` — an adopting project learns the transition exists.
- `test/plan_move.bats` — the refusal case becomes the transition case.

## Acceptance

- The block arrives without `outcome`, `closed`, or `succeeded_by`, and the rest of it travels
  unchanged — `plan_move::reopening_strips_the_terminal_fields`.
- The event names the lane the entry now sits in, and the record validates —
  `plan_move::reopening_leaves_a_valid_record`.
- The closing event is still in the journal after the reopening —
  `plan_move::reopening_keeps_the_closing_event`.
- Reopening into a work lane obeys the eligibility rule — `plan_move::reopening_into_doing_is_gated`.
- The epic arithmetic counts a reopened entry as open — `record::a_reopened_entry_is_open`.
- A gap in `closed.yml` left by a departure is not reported — `check_plan::a_departed_close_is_not_a_defect`.

## Tasks

- [ ] Write the decision record.
- [ ] Remove the refusal and strip the terminal fields in the relocation.
- [ ] Re-read the close-date warning for a lane entries can leave.
- [ ] Turn the refusal case into the transition case and add the rest.
- [ ] State the boundary where the verb is described, and in the shipped method.

## Rabbit holes

- Preserving the old `outcome` somewhere on the entry so nothing is lost — escape: the journal holds
  the close, and a field carrying a superseded outcome is a second store of it.
- Building the rework measure because the reopening is what it counts — escape: that is story 013,
  and this story writes the events it will read.
- Adding a lane for reopened work — escape: the entry goes where the caller says, and a sixth lane
  would be a status field wearing a filename.

## Done when

An entry returns from `closed` through the verb, the record it leaves behind validates, the journal
holds both the close and the return, and no document describes a refusal the program no longer
performs.

## Revisions

None.
