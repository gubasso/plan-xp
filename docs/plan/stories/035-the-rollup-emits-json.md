# 035 — The Rollup Emits JSON

## Goal

The all-epics rollup is parseable, so every consumer of epic progress reads one implementation of the
arithmetic.

## Example

```console
$ plan epics --json | jq '.epics[] | {id, closed_points, total_points, open}'
{ "id": "001", "closed_points": 12, "total_points": 30, "open": 6 }
{ "id": "002", "closed_points": 0,  "total_points": 4,  "open": 2 }
{ "id": "029", "closed_points": 0,  "total_points": 17, "open": 7 }
```

Today the dashboard's scope panel would have to reproduce the arithmetic or scrape a drawing.

## Core

One implementation of the number. A panel, a script, or an agent asking how much of an epic remains
gets the same answer from the same computation, because the composing consumer calls this verb rather
than recomputing.

## In scope

- `--json` on the rollup, under the policy the format record states.
- Per-epic identity, points closed over points total, and the count of entries not yet closed.
- A shared schema definition for the arithmetic, so the single-epic payload and this one cannot drift
  in what a field means.
- Whether the epic is closed out, derived rather than stored, alongside the reminder that closed out
  is not done.

## Out of scope

- A second arithmetic. The rules are `done` delivers, `cut` counts in the denominator alone, and
  `reshaped` counts through its successor, and they exist once.
- Per-epic membership in this payload. Naming one epic is the other verb's job.
- Judging whether an epic should be retired. There is no threshold a tool can pick.
- A completion status stored anywhere.

## Governed by

- `docs/decisions/ADR-0027-a-machine-format-is-a-flag-on-the-verbs-that-have-structure.md` — the
  policy that puts the flag here.
- `docs/decisions/ADR-0029-one-verb-resolves-one-epic-and-another-summarises-them-all.md` — the
  boundary between the two payloads.
- `docs/explanation/plan-record.md` — derived completion, and why closed out is not done.
- `docs/explanation/stories-and-estimation.md` — which outcomes deliver.
- `docs/plan/epics/002-the-dashboard-answers-four-questions.md` — the composition rule that makes
  this verb the owner of the number its scope panel shows.

## Amends

- `docs/explanation/command-surface.md` — the flag on the rollup.
- `docs/explanation/validation.md` — the shared arithmetic definition and what gates it.
- `docs/reference/diagnostics.md` — the flag and its exit behaviour.
- `man/plan.1.scd` — the flag on the command entry.

## Acceptance

- The payload validates against the shipped schema — `plan_epics_json::validates`.
- The rollup and the single-epic plan report identical points for one epic —
  `plan_epics_json::agrees_with_the_single_epic`.
- An epic with no members appears at zero rather than being omitted — `plan_epics_json::empty_epic`.
- An empty `epics/` emits an empty collection and exits 0 — `plan_epics_json::no_epics_is_zero`.
- Emission succeeds with the optional tools absent from `PATH` — `plan_epics_json::no_dependency`.

## Tasks

- [ ] Factor the arithmetic so both payloads call it.
- [ ] Add the flag and the schema definition.
- [ ] Write the agreement case between the two verbs.

## Rabbit holes

- Letting the rollup grow membership because a consumer asks — escape: that consumer wants the other
  verb.
- Two copies of the arithmetic, one per payload — escape: the agreement case fails the moment they
  diverge, which is why it exists.

## Done when

Epic progress has one implementation, both payloads validate, and a composing view can read the
number without computing it.

## Revisions

None.
