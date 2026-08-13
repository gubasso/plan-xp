# 034 — The Plan Lands as a File

## Goal

A session that cannot be handed a pipe is handed a path, and the file at that path is a cache nothing
in the project depends on.

## Example

```console
$ plan epic 029 --json --write
/home/you/.cache/plan-xp/plan-xp/epic-029.json

$ git -C . status --porcelain
```

Today an agent asked to work an epic either re-derives the plan or is handed prose somebody pasted.

## Core

Four properties make the file a cache rather than a store, and each is gated: it is rewritten on
every call, no verb reads it, no check requires it, and no commit contains it. A contributor who
never produces one loses no capability.

## In scope

- `--write`, writing the selected rendering and printing the path on stdout.
- The location under the user cache directory, honouring `XDG_CACHE_HOME` and falling back to the
  documented default, namespaced by the program and then by the project the zone belongs to, so two
  projects on one machine do not collide.
- Creating the directory when it is absent, and reporting the reason when it cannot be written.
- The plan's staleness stated where a reader meets it: the record is the authority, and a file held
  across a close is a file the rank repair has moved underneath.

## Out of scope

- Reading the file back. No verb consumes it, and a flag that did would make it a store.
- A location inside the project. A derived artifact in the record is exactly what the charter's
  no-go names.
- Any gate that requires it to exist. Continuous integration and a fresh clone must be unaffected by
  its absence.
- Pruning, expiry, or a size budget. The file is rewritten in place and there is one per epic.
- Writing without the flag. A read verb that leaves a file behind is a read verb that surprises.

## Governed by

- `docs/decisions/ADR-0028-a-derived-plan-may-be-cached-and-is-never-authoritative.md` — the three
  properties and the store it argues itself apart from.
- `docs/plan/charter.md` — the second-store no-go, and the plain-files-first pillar.
- `docs/decisions/ADR-0016-the-repository-is-self-contained.md` — the clean-clone test this file has
  to pass by being unnecessary.
- `docs/explanation/host-integration.md` — the single assumption plan-xp makes about a host, which
  forbids requiring a writable location of an adopting project.
- `docs/explanation/command-surface.md` — stdout carries data, so the path is the only thing on it.

## Amends

- `docs/explanation/command-surface.md` — a read verb gains a flag that writes outside the project,
  and the boundary that keeps it a read.
- `docs/reference/diagnostics.md` — the flag, and the failure when the cache directory is unwritable.
- `man/plan.1.scd` — the flag and the location it resolves.

## Acceptance

- The path is the only thing on stdout — `plan_epic_write::path_on_stdout`.
- `XDG_CACHE_HOME` is honoured, and its absence resolves the documented default —
  `plan_epic_write::respects_the_cache_home`.
- Two projects with the same epic id write to different paths —
  `plan_epic_write::projects_do_not_collide`.
- A second call rewrites the file rather than appending or accumulating —
  `plan_epic_write::rewritten_in_place`.
- The written file leaves the working tree clean — `plan_epic_write::nothing_enters_the_record`.
- Every verb and the linter behave identically with the cache directory removed —
  `plan_epic_write::absence_changes_nothing`.
- An unwritable cache directory fails with the reason and does not write a partial file —
  `plan_epic_write::unwritable_is_reported`.

## Tasks

- [ ] Resolve the cache location and create it.
- [ ] Write through a temporary path so a failure leaves no partial file.
- [ ] Write the absence case, which is the one that proves the file is a cache.

## Rabbit holes

- Adding a flag to read the cache back because a caller asks for one — escape: the record is one
  call away and a stale read is worse than a slow one.
- Stamping the file so a reader can judge its age — escape: any age is stale against a record that
  moved, and the stamp invites trust the file has not earned.

## Done when

A session is pointed at a path, the project builds and gates identically with the cache absent, and
nothing the program does reads what the flag wrote.

## Revisions

None.
