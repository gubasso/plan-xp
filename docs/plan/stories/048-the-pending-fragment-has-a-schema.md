# 048 — The Pending Fragment Has a Schema

## Goal

A pending capture has a shape a consumer validates before any verb reads one, and the worked example
carries a fragment, so the state is gated rather than merely permitted.

## Example

```yaml
lane: backlog
after: null
captured: "2026-08-14T09:41:07Z"
entry:
  id: rate-limit-the-search-endpoint-a7f3
  type: story
  points: 2
  summary: "Bounds the search endpoint to a stated request rate, so one client cannot exhaust the pool the whole tenancy shares."
  needs: []
  epic: session-hardening-c4d1
```

Today there is no such file and no shape for one, so the first verb to read a fragment would be the
first thing to decide what a fragment is.

## Core

The schema owns what one file can answer alone, and nothing else. A field the record already holds
does not appear, an unknown field is a typo rather than an extension point, and the fields a fragment
shares with a lane entry are the same definitions rather than a second copy of them.

A gate that never selects a file is a gate that reads as passing. The worked example carries a
permanently pending fragment for exactly that reason.

## In scope

- A third shipped schema, alongside the two that exist.
- The lane target restricted to the two planning lanes, the position as null or one id, the captured
  instant, and an entry object reusing the lane entry's own field definitions.
- The closing fields forbidden, because a capture cannot be a close.
- The metaschema hook's selector and the schema arm of the test recipe, both widened.
- A new instance hook selecting the pending directories by shape, unlike the lane hook that names its
  files, because a lane set is fixed and a pending set is open.
- One sentence in the validation page explaining that difference, so the next reader does not correct
  it.
- One permanently pending fragment in the worked example.

## Out of scope

- Reading a fragment. No program consumes one until the next story.
- The linter's cross-file judgments about fragments. Those need the record library and are the next
  story's work.
- A pending directory in the payload. It is created on demand and its absence is legal.
- Any field that duplicates what a lane file holds once the entry has landed.

## Governed by

- `docs/decisions/ADR-0034-a-concurrent-capture-is-a-lane-delta.md` — what a fragment carries, and the
  two bounds this schema encodes.
- `docs/explanation/validation.md` — the split between the schema and the linter, and the canonical
  YAML subset a dependency-free reader can parse.
- `docs/reference/lane-entry.md` — the field definitions this schema reuses rather than restates.
- `AGENTS.md` — the rule that a shipped artifact carries a hook, a case, and its tools in the same
  change.
- `docs/decisions/ADR-0006-plan-parameters-live-in-a-validated-config-file.md` — the precedent for a
  shipped schema a consumer validates against.

## Amends

- `share/schema/plan-pending.schema.json` — new: the fragment's shape.
- `.pre-commit-config.yaml` — the metaschema selector, and a new instance hook.
- `justfile` — the schema arm of the test recipe, and the release-archive member list.
- `docs/explanation/validation.md` — why the pending gate is shaped unlike the lane gate.
- `docs/reference/plan-zone-layout.md` — the pending directory.

## Acceptance

- The schema is valid against its metaschema — the `plan-schema-metaschema` hook, widened.
- An unknown field fails — `plan_validate::pending_rejects_an_unknown_field`.
- A points value outside the scale fails and one inside it passes — `plan_validate::pending_points_enum`.
- A fragment naming a work lane fails — `plan_validate::pending_targets_a_planning_lane`.
- A fragment carrying a closing field fails — `plan_validate::pending_is_never_a_close`.
- The worked example's fragment validates and the example still passes the linter —
  `check_plan_content::smoke`.
- The schema reaches the release archive — the dist arm of the test recipe.

## Tasks

- [ ] Write the schema, reusing the lane entry's field definitions.
- [ ] Widen the metaschema hook and the schema test arm.
- [ ] Add the instance hook, selecting by shape.
- [ ] Add the worked example's fragment.
- [ ] Add the schema to the release-archive member list.

## Rabbit holes

- Enumerating the pending files in the hook the way the lane hook does — escape: a pending set is
  open, and an enumeration would go stale on the first capture.
- Adding a status or a priority field because a fragment feels like a ticket — escape: the record has
  neither, and a fragment may not introduce one.
- Copying the lane entry's field rules instead of referring to them — escape: two copies drift, and
  the point of one schema is that they cannot.

## Done when

A fragment validates against a schema this project ships and gates, a malformed one fails at a hook
rather than at a verb, and the worked example proves the gate selects something.

## Revisions

None.
