# Config

`.plan-xp.yml` at the project root carries what a tool needs and the record cannot supply. Every
required key is required outright and none has a default.

The file is validated by
[`share/schema/plan-config.schema.json`](../../share/schema/plan-config.schema.json), which sets
`additionalProperties: false` at both levels: an unknown key is a typo, not an extension point.

## The three required keys

| Key                     | Type                | Relative to      | What it states                       |
| ----------------------- | ------------------- | ---------------- | ------------------------------------ |
| `plan_dir`              | relative path       | the project root | where this zone sits                 |
| `iteration.start`       | ISO date            | —                | the first day of the first iteration |
| `iteration.length_days` | integer, at least 1 | —                | the iteration length in days         |

```yaml
plan_dir: docs/plan
iteration:
  start: "2026-08-17"
  length_days: 14
```

A project whose documentation directory is `_docs` writes `plan_dir: _docs/plan`. A project that
nests the zone deeper writes `plan_dir: docs/work/plan`. Both are ordinary, and neither is more
correct than the other.

## The optional commit block

One block is optional, and its absence is not a default:

```yaml
commit:
  type: docs
  scope: plan
```

Present, `plan move` commits each transition it performs. Absent, `move` writes the record, reports
what it wrote, and commits nothing — which is also what `--no-commit` does for a project that has the
block. Both keys are required whenever the block exists, because a message with an empty scope is not
a convention anybody chose.

The reasoning, and why the message shape is fixed rather than configurable, is
[ADR-0025](../decisions/ADR-0025-a-transition-commit-is-generated-and-opt-in.md).

## Why there is no default

A default here would be plan-xp asserting a directory layout it deliberately does not assume.
`docs/plan` is the most common answer and it is still an answer a project gives, not one the tool
gives on the project's behalf. A value nobody wrote down is a value nobody can be wrong about, and an
outbound reference resolving against a silently guessed root fails in a way that looks like a broken
reference rather than like a missing setting.

## What a path may contain

`plan_dir` accepts one or more segments of `A-Z a-z 0-9 _ . -` joined by single slashes.

Rejected, and why:

- an absolute path, because it resolves on one machine only;
- a trailing slash or an empty segment, because a path a tool joins to another must have exactly one
  spelling;
- a `.` or `..` segment, for the same reason.

## Where the file sits, and what that buys

The project root is the directory holding this file. Nothing is derived: a reader walks up from the
zone it was handed until it finds `.plan-xp.yml`, and the directory it stops in is the root every
`Amends` path resolves against. See [Host integration](../explanation/host-integration.md).

The name is hidden and carries the product rather than the command, because `plan.yml` at a project
root reads as a plan document in a repository whose subject is plans.

## Diagnostics

| Condition                                             | Class   | Effect                                    |
| ----------------------------------------------------- | ------- | ----------------------------------------- |
| no `.plan-xp.yml` at or above the zone                | failure | exits non-zero; no root is guessed        |
| a required key is absent                              | failure | exits non-zero, naming the field          |
| `plan_dir` names a directory other than the one given | failure | exits non-zero, naming both               |
| a key is present but malformed                        | failure | reported by the schema, not by the linter |

Presence is the linter's half of the split and types are the schema's, so a zone with no schema
runner still fails on a missing anchor rather than reporting a skipped check. The reasoning is
[ADR-0009](../decisions/ADR-0009-the-config-file-is-required.md).

## What reads it

Today, the project-root computation and the zone agreement. `iteration` is read by nothing that ships
in this build: it is the anchor a velocity view needs, and that view is
[a story](../plan/stories/012-plan-velocity.md), not a command. It is validated now so that a record
written today is already correct when the view arrives.
