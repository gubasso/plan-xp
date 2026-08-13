# 033 — `plan epic` Emits JSON

## Goal

An agent parses the execution plan instead of reading a drawing, against a shape this project ships
and gates.

## Example

```console
$ plan epic 029 --json | jq '.eligible[0]'
{
  "id": "030",
  "slug": "the-machine-format-and-the-cached-plan",
  "type": "chore",
  "points": 2,
  "lane": "backlog",
  "epic": "029",
  "path": "docs/plan/stories/030-the-machine-format-and-the-cached-plan.md",
  "needs": []
}
```

Today the only machine-readable form is the record itself, which puts the search, the closure, and
the arithmetic back on the caller.

## Core

The output validates against a schema shipped beside the program, so the shape is proved rather than
described. Emission needs nothing beyond the base runtime, because a consumer of a plan cannot be
asked to install a tool to receive one.

## In scope

- `--json`, emitting the same answer the terminal render computes.
- `share/schema/plan-epic.schema.json`, listing the epic's own fields, the two groups, and the
  per-entry fields, with no additional properties.
- Escaping written by hand, exercised against a summary carrying a quotation mark and a backslash.
- Paths relative to the project root, so a consumer joins them to a root it already knows.
- The reading that keeps the epic from becoming a sequencing fact, stated in the schema description:
  the plan is authoritative for what serves the epic and what each entry waits on, and its ordering
  past the eligible set is the graph's, not a schedule.
- The bare invocation's listing under the same flag.

## Out of scope

- A second computation. The flag selects a rendering of an answer that already exists.
- A field the record does not hold. Every key traces to an entry, a document path, or the arithmetic.
- An emitter that depends on an optional tool. A format that degrades is not a format.
- A version field on the payload. The schema ships with the program that emits it, and a payload
  claiming its own version is a second place to keep one number.
- A timestamp. The record is the authority and a stamp invites a reader to trust the file instead.

## Governed by

- `docs/decisions/ADR-0027-a-machine-format-is-a-flag-on-the-verbs-that-have-structure.md` — why the
  flag lands here and not in the frame.
- `docs/explanation/validation.md` — the schema-and-linter split, and what a shipped schema obliges.
- `docs/explanation/command-surface.md` — stdout carries data, stderr carries everything else, which
  is what lets the payload be piped whole.
- `docs/decisions/ADR-0012-a-program-may-declare-optional-runtime-dependencies.md` — the rule that an
  optional tool may improve output and never carry it.
- `docs/reference/lane-entry.md` — the fields an entry holds, and their exact types.

## Amends

- `docs/explanation/validation.md` — a third schema, and what it gates.
- `docs/explanation/command-surface.md` — the format policy as it applies to this verb.
- `docs/reference/diagnostics.md` — the flag and its exit behaviour.
- `man/plan.1.scd` — the flag on the command entry.

## Acceptance

- The payload validates against the shipped schema — `plan_epic_json::validates`.
- A summary carrying a quotation mark and a backslash round-trips — `plan_epic_json::escaping`.
- The JSON and the terminal render report the same points and the same groups —
  `plan_epic_json::agrees_with_the_render`.
- An epic with no members emits empty groups rather than nulls — `plan_epic_json::empty_epic`.
- Emission succeeds with the optional tools absent from `PATH` — `plan_epic_json::no_dependency`.
- The schema rejects an additional property — `plan_epic_json::schema_is_closed`.

## Tasks

- [ ] Write the schema and add it to the schema gate.
- [ ] Emit the payload from the answer 032 already computes.
- [ ] Write the escaping case against a summary built to break it.
- [ ] Add the payload to the release tarball's asserted contents.

## Rabbit holes

- Reaching for a JSON tool to emit JSON — escape: the fields are constrained by the schema the record
  already enforces, so escaping is small and testable.
- Recomputing the plan under the flag — escape: one answer, two renderings.

## Done when

A consumer parses the plan without reading the record, the schema is gated rather than asserted, and
the same answer reaches a terminal and a pipe.

## Revisions

None.
