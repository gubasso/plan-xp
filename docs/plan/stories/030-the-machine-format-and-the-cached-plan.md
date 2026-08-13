# 030 — The Machine Format and the Cached Plan

## Goal

Three decisions this end state depends on are recorded before the code that assumes them, each
carrying the options it beat.

## Example

```text
docs/decisions/ADR-0027-a-machine-format-is-a-flag-on-the-verbs-that-have-structure.md
docs/decisions/ADR-0028-a-derived-plan-may-be-cached-and-is-never-authoritative.md
docs/decisions/ADR-0029-one-verb-resolves-one-epic-and-another-summarises-them-all.md
```

Today the machine-format question sits under `Unresolved` in the command surface, where it reads as
an oversight rather than as a question nobody has answered yet.

## Core

Each record states what it rejected and why. A decision that names only what was chosen leaves the
next reader to rediscover the alternatives and reopen the question.

## In scope

- The machine format as a verb-local flag: the alternative is the global `--json` the command surface
  names, and the argument against it is that it obliges a drawing to define a shape it does not have.
- The cached plan, argued against the charter's second-store no-go and against the per-user store
  epic 022 rejects. The distinguishing properties are that it is rewritten on every call, read by
  nothing, and required by no gate — so a contributor who never produces one loses no capability.
- Why two epic verbs coexist one letter apart, which is otherwise a surface that reads as an
  accident. The alternative is one verb whose behaviour changes with an argument.
- Each record at or below 350 words, with exactly one `Status`.

## Out of scope

- Deciding the output shape. A schema is a specification and belongs to the story that ships it.
- A record for the verb name itself. Naming is not hard to reverse while the verb is unshipped.
- Amending ADR-0005. Nothing here changes what an epic is; the verb reads the record ADR-0005
  already describes.

## Governed by

- `docs/decisions/template.md` — the record shape and the valid statuses.
- `docs/explanation/command-surface.md` — the unresolved machine-format item, the exit-code contract,
  and the stance that `next` needs no flag because its one format is already parseable.
- `docs/plan/charter.md` — the second-store no-go the cache has to argue itself inside.
- `docs/decisions/ADR-0016-the-repository-is-self-contained.md` — the clean-clone test.
- `docs/plan/epics/022-a-lane-change-is-a-recorded-event.md` — the per-user store it rejects, and the
  reasons, which the cache record has to answer rather than ignore.

## Amends

- `docs/decisions/ADR-0027-a-machine-format-is-a-flag-on-the-verbs-that-have-structure.md` — new: the
  format policy and the global flag it rejects.
- `docs/decisions/ADR-0028-a-derived-plan-may-be-cached-and-is-never-authoritative.md` — new: the
  three properties that separate a cache from a store.
- `docs/decisions/ADR-0029-one-verb-resolves-one-epic-and-another-summarises-them-all.md` — new: the
  split between the two epic verbs.
- `docs/explanation/command-surface.md` — the machine-format item leaves `Unresolved` and becomes a
  stated policy.

## Acceptance

- Each of the three records carries exactly one `Status` line — `decisions::one_status`.
- Each is at or below 350 words — `decisions::within_budget`.
- Each names at least two considered options — `decisions::alternatives_recorded`.
- `Unresolved` in the command surface no longer names a machine format —
  `decisions::the_format_item_is_answered`.

## Tasks

- [ ] Write ADR-0027 from the command surface's own framing of the question.
- [ ] Write ADR-0028 against the charter and against epic 022's reasoning.
- [ ] Write ADR-0029.
- [ ] Replace the `Unresolved` bullet with the stated policy.

## Rabbit holes

- Specifying the JSON shape inside ADR-0027 — escape: the record decides where a format may live,
  and the schema shipped by 033 decides what it contains.
- Arguing the cache by asserting it is not a store — escape: name the three properties and let each
  be gated by 034.

## Done when

The three records are `Accepted`, the command surface states the format policy rather than listing it
as open, and every claim the later stories rely on has a record to cite.

## Revisions

None.
