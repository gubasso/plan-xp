# 058 — Two Writers Cannot Lose a Transition

## Goal

Two transitions performed at the same moment both survive, so a record maintained by several people
and several agents cannot quietly end up holding one of them.

## Example

```console
$ plan move 041 --to doing & plan move 042 --to doing & wait
docs/plan/lanes/todo.yml     -1 entry
docs/plan/lanes/doing.yml    +1 entry
docs/plan/lanes/todo.yml     -1 entry
docs/plan/lanes/doing.yml    +1 entry

$ plan validate
ok: 49 stories, 7 epics, 2 open questions
```

Today both runs report success and one entry is back in `todo.yml`: each read the lane before either
wrote, and the second rename replaced the first result entire.

## Core

The verb's safety is per-run and stops at the process boundary. Every check runs before the first
byte and both lane files are built whole before either is installed, which makes one run all-or-
nothing and says nothing about two.

The record is a set of files and the writers are separate processes, so the exclusion has to be a
lock on the zone rather than care inside a run. It is held across the read as well as the write,
because the lost update is decided when the second process reads a lane the first has not yet
replaced.

## In scope

- An exclusive lock on the plan zone, taken by every verb that writes a maintained record and held
  from the first read to the last rename.
- The rank repair inside the same holding, since it reads and rewrites the lane files a transition
  just changed.
- A waiting caller that says it is waiting, and a bounded wait that fails with the holder named
  rather than blocking a session forever.
- A lock file that is a lock and not a record: outside the zone's tracked content, absent from a
  clone, and answering no question about the plan.
- A stale holding released rather than inherited, so a killed run does not lock the record until
  somebody finds the file.

## Out of scope

- Locking the read-only verbs. `next`, `epic`, `epics`, and `validate` write nothing, and a reader
  that blocked on a writer would make a report cost a wait.
- Coordinating across machines. The zone is a directory on one filesystem, and a lock is worth
  exactly what that filesystem promises.
- Any protocol between agents about who works on what. The lock is about a file being replaced, not
  about who is allowed to plan.
- A transaction spanning several verbs. One invocation is the unit, and a caller wanting more can
  hold the lock the same way.

## Governed by

- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — the writer's four guarantees, which
  are about one run and which this leaves unchanged.
- `docs/decisions/ADR-0031-the-plan-record-stays-in-version-control.md` — concurrent writers are the
  program's problem rather than a store's, which is the obligation this discharges.
- `docs/explanation/command-surface.md` — which verbs write, and where a verb resolves its zone.
- `docs/explanation/validation.md` — the dependency-free runtime any new mechanism has to fit in.
- `docs/reference/diagnostics.md` — the exit codes, and which class a refusal to wait belongs to.

## Amends

- `lib/lock.sh` — new: taking, holding, and releasing the zone lock.
- `libexec/commands/cmd_move.sh` — the transition runs under the lock.
- `libexec/commands/cmd_fix.sh` — the repair runs under the lock.
- `docs/explanation/command-surface.md` — what a writing verb holds while it writes.
- `docs/reference/diagnostics.md` — the wait, the timeout, and the code it exits with.
- `flake.nix` — the lock utility is in the devShell.
- `test/plan_lock.bats` — new: the concurrency cases.

## Acceptance

- Two concurrent moves both land, and the record holds both — `plan_lock::two_moves_both_survive`.
- A second writer waits rather than proceeding — `plan_lock::a_writer_waits_for_the_holder`.
- A caller that waited past the bound exits naming the holder — `plan_lock::a_bounded_wait_fails_clearly`.
- A killed holder does not lock the record — `plan_lock::a_dead_holder_releases`.
- A read-only verb never waits — `plan_lock::readers_do_not_block`.
- The lock file is in no clone and answers no question — `plan_lock::the_lock_is_not_a_record`.

## Tasks

- [ ] Write the lock library.
- [ ] Put both writing verbs under it, read included.
- [ ] Add the wait message, the bound, and the exit code.
- [ ] Write the concurrency cases.
- [ ] Document what a writing verb holds.

## Rabbit holes

- Locking per lane file because a transition touches two — escape: the repair reads all of them, and
  two locks is a deadlock waiting for the first caller who takes them in the other order.
- Building a queue so waiting callers run in order — escape: nothing needs fairness, and a queue is
  state about the lock that outlives it.
- Locking the readers for consistency — escape: a report is a snapshot, and a stale one costs a rerun
  where a blocked one costs a session.

## Done when

Two writers running at once both leave their transition in the record, a caller that has to wait is
told so, and no killed run leaves the zone locked.

## Revisions

None.
