# 057 — Deleting an Entry Leaves a Tombstone

## Goal

An entry that should never have existed leaves the record through the program, and the id it held is
never handed to anything else.

## Example

```console
$ plan delete 041
docs/plan/lanes/backlog.yml    -1 entry
docs/plan/stories/041-a-mistyped-story.md    removed
docs/plan/journal/041.tsv      +1 event  backlog -> deleted
```

Today the only way through is to delete two files by hand, which leaves the id free for the next
entry to claim and every reference that named it pointing at something new.

## Core

An entry decided against and an entry that should not exist are different, and only the second is a
deletion. `cut` keeps the first in `closed.yml` with its points in the denominator, because an epic
that promised work and dropped it should say so.

A deletion keeps nothing but the journal, which becomes the tombstone. That is what burns the id:
`needs`, `succeeded_by`, and `Blocks` all name ids, so an id handed out twice would silently re-point
a reference nobody edited.

## In scope

- `plan delete <id>`, removing the entry from its lane and its story document from `stories/`, and
  appending a `<lane> -> deleted` event.
- The refusal when anything still names the id: an entry that needs it, a `succeeded_by` that names
  it, or a `Blocks` line that lists it. A dangling reference is what deletion must not create.
- A tombstone recognised by the linter: a journal whose last event is `deleted` is exempt from the
  in-no-lane failure and from the lane-agreement invariant, and is held to the rest.
- The id burned, as a check: an entry claiming an id a tombstone holds is a failure that names both.
- The same preflight discipline `move` carries, so a refused deletion writes nothing.

## Out of scope

- Deleting an epic document, or any file the entry merely referenced. The verb removes the entry and
  the story that is one-to-one with it.
- A reason on the event. The journal is three columns and no measure reads a fourth.
- Recovering a deleted entry. Version control holds the removed file, and a verb that undid this
  would need the id back, which is the one thing deletion spends.
- Replacing `cut`. An entry decided against still closes, and its points still count against what was
  promised.

## Governed by

- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — what a writer of this record may do,
  and the guarantees a second one inherits.
- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — the event is the source, which
  is why a deletion is recorded rather than merely performed.
- `docs/decisions/ADR-0024-a-transition-journal-is-one-stream-per-entry.md` — one stream per entry,
  which is what lets a tombstone outlive the entry without a shared file to prune.
- `docs/explanation/transition-journal.md` — the journal-or-nothing rule the exemption is carved out
  of.
- `docs/explanation/stories-and-estimation.md` — what `cut` delivers, and why a deletion is not it.

## Amends

- `docs/decisions/ADR-0033-a-deletion-is-recorded-and-burns-the-id.md` — new: why an id is never
  reissued, and what the tombstone is.
- `libexec/commands/cmd_delete.sh` — new: the verb.
- `libexec/plan-lint` — the tombstone exemption and the reissued-id failure.
- `bin/plan` — the verb reaches dispatch.
- `completions/plan.bash` — the verb completes.
- `man/plan.1.scd` — the verb is documented where the others are.
- `docs/explanation/command-surface.md` — a tenth verb, and the second that writes a maintained
  record.
- `docs/reference/diagnostics.md` — the modes table, the exit codes, and the two new checks.
- `docs/explanation/transition-journal.md` — what a tombstone is and what it is exempt from.
- `share/init/AGENTS.md` — an adopting project learns which removal is which.
- `test/plan_delete.bats` — new: the verb's cases.

## Acceptance

- The entry and its story document both go, and the journal gains the final event —
  `plan_delete::removes_the_entry_and_the_story`.
- A referenced id is refused and the reference is named —
  `plan_delete::refuses_an_id_something_still_names`.
- A refused deletion writes nothing — `plan_delete::preflight_writes_nothing`.
- The record validates after a deletion, tombstone and all —
  `plan_delete::leaves_a_valid_record`.
- An entry claiming a burned id fails, naming the tombstone — `check_plan::a_burned_id_is_refused`.
- A tombstone is exempt from the in-no-lane failure — `check_plan::a_tombstone_is_not_an_orphan`.

## Tasks

- [ ] Write the decision record.
- [ ] Build the verb, preflight first.
- [ ] Teach the linter the tombstone and the burned id.
- [ ] Wire dispatch, completion, and the man page.
- [ ] Write the cases and the documentation.

## Rabbit holes

- A sixth lane file for deleted entries — escape: a deleted entry is in no lane, and a file holding
  them is `closed.yml` with a worse name.
- An undelete verb because deletion feels unsafe — escape: the refusal on a referenced id is the
  safety, and version control holds the file.
- Carrying a reason into the journal — escape: three columns, and the commit message is where a
  reason already goes.

## Done when

An entry that should not exist is removed by the program rather than by hand, nothing that names it
is left dangling, and no later entry can be issued the id it held.

## Revisions

None.
