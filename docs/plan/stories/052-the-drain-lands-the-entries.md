# 052 — The Drain Lands the Entries

## Goal

The drain writes: each resolved entry is appended to the lane it claimed, at the position it claimed,
and its fragment is removed — under the same guarantees every other verb that writes this record
already gives.

## Example

```console
$ plan land docs/plan
backlog  rate-limit-the-search-endpoint-a7f3   bottom
todo     drop-the-legacy-header-9b21           after audit-the-headers-4c88
2 landed, 2 fragments removed

$ plan land docs/plan
nothing to land
```

Today the same act is a person opening a lane file, pasting an entry, deleting a note, and hoping the
ranking rules still hold.

## Core

This is the third verb that writes a record a person maintains, so it inherits the four guarantees
without exception: deterministic, byte-identical for everything it did not touch, idempotent, and
never canonicalising an order somebody chose.

It is all or nothing. A drain that landed three fragments of five leaves a person reconstructing
which, and the whole value of the act is that it can be read as one diff.

## In scope

- Appending each resolved entry to its claimed lane at its claimed position.
- Removing each landed fragment.
- A refusal, writing nothing, if any content check fails or the result would be cyclic.
- Idempotence: a second run with nothing pending is a no-op that succeeds.
- The decision, stated rather than left implicit, that the drain does not repair ranking afterwards.

## Out of scope

- Repairing the ranking. A verb that writes and then reorders is two acts a reviewer cannot separate
  in one diff; the rank repair is deliberate and already has a verb.
- Any invocation of a version control, including to remove a fragment. A plain removal is the act.
- Landing into a work lane. That is a transition and it owes an event.
- Being wired into a hook. No hook invokes the verb that writes, for the same reason none invokes the
  rank repair.
- Partial success under any flag.

## Governed by

- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — the terms a program writes a record
  under.
- `docs/explanation/validation.md` — the writer's four guarantees, stated once and inherited here.
- `docs/plan/stories/051-the-drain-reports-before-it-writes.md` — the resolved order and the drift
  vocabulary this half acts on.
- `docs/explanation/plan-record.md` — the two ranking rules the landed record has to satisfy or
  report, and the rule that a legal order is never normalised.
- `docs/decisions/ADR-0034-a-concurrent-capture-is-a-lane-delta.md` — the lanes a fragment may claim.
- `docs/reference/diagnostics.md` — the exit codes a refusal uses.

## Amends

- `docs/explanation/validation.md` — the third writing verb and what it guarantees.
- `docs/reference/diagnostics.md` — the modes table and the refusals.
- `man/plan.1.scd` — the command entry gains its writing mode.

## Acceptance

- An entry lands in its claimed lane with every field the fragment carried — `plan_land::lands_the_entry`.
- The fragment is gone and nothing else in the zone changed — `plan_land::removes_the_fragment`,
  `plan_land::untouched_entries_are_byte_identical`.
- A second run with nothing pending succeeds and writes nothing — `plan_land::is_idempotent`.
- A result that would be cyclic is refused and nothing is written — `plan_land::refuses_a_cyclic_result`.
- One failing fragment lands none of them — `plan_land::lands_all_or_none`.
- The landed record validates, and a ranking failure is reported rather than repaired —
  `plan_land::the_landed_record_validates`, `plan_land::writes_no_reordering`.
- This project's own zone passes after a landing — the `plan-linter-self` hook.

## Tasks

- [ ] Add the writing mode behind the resolved order the report already produces.
- [ ] Append at the claimed position and remove the fragment.
- [ ] Implement the all-or-nothing refusal, including the cycle check.
- [ ] Write the guarantee cases, byte-identity first.
- [ ] Extend the manual page entry.

## Rabbit holes

- Repairing the ranking because the landed record reports a ranking failure — escape: report it; the
  rank repair is a separate act a person runs and reads.
- Removing the fragment through a version control so the deletion is staged — escape: the program
  speaks to the filesystem, and staging is the operator's business.
- Landing what it can and reporting the rest — escape: all or nothing, and say why in the refusal.

## Done when

A drain lands every pending entry or none, leaves everything it did not touch byte-identical, is safe
to run twice, and produces a record that passes this project's own linter.

## Revisions

None.
