# 025 — `plan move` Performs the Transition

## Goal

One command moves an entry between lanes, records when it happened, and leaves the ranking legal, so
the three-file edit a person or an agent does by hand becomes one act that either happens or does
not.

## Example

```console
$ plan move 013 --to doing
docs/plan/lanes/todo.yml     -1 entry
docs/plan/lanes/doing.yml    +1 entry
docs/plan/journal/013.tsv    +1 event  todo -> doing
docs/plan/lanes/todo.yml     reordered 1 entry

$ plan move 013 --to doing
plan move: 013 is already in doing
$ echo $?
2

$ plan move 009 --to doing
plan move: 009 needs 007, which is not closed
$ echo $?
1
```

Today the same change is a cut, a paste, a re-rank by eye, and no record that it happened.

## Core

Every check runs before the first byte is written. The verb either performs the whole transition —
both lane files, the journal, and the repair — or it writes nothing and says which check stopped it.

The caller names the destination. `move` never chooses one, so the rule that lane membership is a
human decision is unchanged by a verb that finally performs it.

## In scope

- `plan move <id> --to <lane>`, taking the zone the way every reading verb already does: discovered
  by the upward walk, or named as the optional argument.
- The preflight, entire, before any write: the record validates as it stands; the id exists in
  exactly one lane; the destination is one of the five and is not the lane it is already in; and
  moving into `doing` or `review` requires every id in `needs` closed and no open question naming it.
- The closing arguments: `--to closed` requires `--outcome`, `reshaped` additionally requires
  `--succeeded-by`, and `--outcome` outside a close is a usage error. `--closed` defaults to today in
  UTC so the field and the event cannot disagree.
- The write, in one order, reported line by line: the entry's block leaves the source lane file,
  arrives in the destination, gains `outcome` and `closed` when the destination is `closed`, the
  event is appended to the journal, and the rank repair runs last.
- The block travels unchanged. `move` relocates original lines and never re-serialises YAML, so a
  comment, a `note`, and a blank line survive the transition — the property that makes the resulting
  diff reviewable.
- `--dry-run`, printing the same report and writing nothing, because a writer whose preflight cannot
  be inspected is a writer people run in a scratch clone first.
- The failure taxonomy: a check that did not hold exits 1, and an invocation that was wrong exits 2.
  Being already in the destination lane is the second, not the first.

## Out of scope

- Committing. That is 026, and a writer proved separately from its commit is a writer that can be
  used with `--no-commit` and still be correct.
- Choosing a destination. No heuristic, no next-lane default, no promotion. The rule ADR-0004 states
  is about the tool, not about the flag it is reached by.
- Backdating. `--at` would make every recorded instant a claim rather than an observation, and the
  one place it is legitimate is a migration this project does not need.
- Creating an entry, editing a summary, or changing points. `move` moves.
- Moving more than one entry per invocation. One transition is one event and one report.
- Repairing anything but rank order. The repair that runs is the one 016 named, under the four
  guarantees it already carries.

## Governed by

- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — the four guarantees, which of them
  bind a relocating writer, and the sentence about lane membership this verb must not cross.
- `docs/decisions/ADR-0020-the-scaffold-writes-only-what-it-creates.md` — the precedent that a second
  writer carries its own guarantees rather than the repairing writer's four, and how a preflight that
  runs entirely before the first byte is stated.
- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — why the event is written at
  the moment of the move.
- `docs/reference/transition-journal.md` — the line this verb appends.
- `docs/explanation/plan-record.md` — eligibility, the two ranking rules, and the append-only order
  of `closed.yml`.
- `docs/explanation/command-surface.md` — dispatch, the zone resolution a reading verb uses, and the
  one-public-function rule for a verb file.
- `docs/reference/diagnostics.md` — the three exit codes and which failure is which.

## Amends

- `docs/explanation/command-surface.md` — the program has a second verb that writes the record, and
  the guarantees it carries.
- `docs/explanation/validation.md` — the writer section names two writers and what separates them.
- `docs/explanation/plan-record.md` — a lane move is an act with a record, not only a diff.
- `docs/reference/diagnostics.md` — the verb, its arguments, and its exit codes.
- `man/plan.1.scd` — one verb leaves the unimplemented list.
- `completions/plan.bash` — the verb, its flags, and the five lane names.

## Acceptance

- A legal move relocates the block and appends one event — `plan_move::moves_and_records`.
- The block comes out byte-identical apart from the fields a close adds, comments and notes included
  — `plan_move::block_survives`.
- A failed check writes nothing at all, in either lane file or the journal —
  `plan_move::preflight_writes_nothing`.
- A move into `doing` with an open dependency exits 1 and names the dependency —
  `plan_move::ineligible_destination`.
- A move into `doing` blocked by an open question exits 1 and names the question —
  `plan_move::blocked_by_question`.
- Closing without `--outcome` exits 2 — `plan_move::close_requires_outcome`.
- `reshaped` without `--succeeded-by` exits 2 — `plan_move::reshaped_requires_successor`.
- The `closed` field and the closing event carry the same date — `plan_move::close_dates_agree`.
- The record validates after every legal move, including the ranking rules —
  `plan_move::leaves_a_valid_record`.
- `--dry-run` prints the report and changes no file — `plan_move::dry_run_is_read_only`.
- A move into a lane the entry already occupies exits 2 — `plan_move::already_there`.

## Tasks

- [ ] Write `libexec/commands/cmd_move.sh` with one public function.
- [ ] Implement the preflight as one pass that reports the first check that failed.
- [ ] Implement the block relocation over original lines.
- [ ] Append the event, and add the close fields when the destination is `closed`.
- [ ] Call the rank repair last and report what it changed.
- [ ] Add the completion, the man page section, and the diagnostics entry.
- [ ] Write the cases, including a fixture record for each refusal.

## Rabbit holes

- Re-serialising the lane file because relocating a block by line is fiddly — escape: a re-serialised
  file loses comments and modelines, and the diff stops being reviewable, which is the whole return
  on ADR-0002.
- Letting the preflight write the source lane file before checking the destination — escape: a half
  transition is a record in a state no gate describes.
- Adding a next-lane default so the common case is shorter — escape: the destination is the decision,
  and a default would make the tool the one deciding.
- Running the repair before the journal append — escape: the report order is the write order, and a
  reader who sees the repair line believes the event landed.
- Reimplementing eligibility inside the verb — escape: the linter already computes it; call the same
  code or the two will disagree about what blocks.

## Done when

An entry changes lane by one command, the journal gains exactly one event per transition, a refused
move leaves the tree untouched, and the record validates after every move this suite performs.

## Revisions

None.
