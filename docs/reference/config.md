# Config

`<plan zone>/config.yml` carries what a tool needs and the record cannot supply. Every key is
required and none has a default.

The file is validated by
[`share/schema/plan-config.schema.json`](../../share/schema/plan-config.schema.json), which sets
`additionalProperties: false` at both levels: an unknown key is a typo, not an extension point.

## The three keys

| Key                     | Type                | Relative to      | What it states                       |
| ----------------------- | ------------------- | ---------------- | ------------------------------------ |
| `docs_root`             | relative path       | the project root | where the project keeps documents    |
| `plan_zone`             | relative path       | `docs_root`      | where this zone sits inside them     |
| `iteration.start`       | ISO date            | —                | the first day of the first iteration |
| `iteration.length_days` | integer, at least 1 | —                | the iteration length in days         |

```yaml
docs_root: docs
plan_zone: plan
iteration:
  start: "2026-08-17"
  length_days: 14
```

A project whose documentation root is `_docs` writes `docs_root: _docs`. A project that nests the
zone deeper writes `plan_zone: work/plan`. Both are ordinary, and neither is more correct than the
other.

## Why there is no default

A default here would be plan-xp asserting a directory layout it deliberately does not assume.
`docs/plan` is the most common answer and it is still an answer a project gives, not one the tool
gives on the project's behalf. A value nobody wrote down is a value nobody can be wrong about, and
an outbound reference resolving against a silently guessed root fails in a way that looks like a
broken reference rather than like a missing setting.

## What a path may contain

Both path keys accept one or more segments of `A-Z a-z 0-9 _ . -` joined by single slashes.

Rejected, and why:

- an absolute path, because it resolves on one machine only;
- a trailing slash or an empty segment, because a path a tool joins to another must have exactly one
  spelling;
- a `.` or `..` segment, for the same reason.

## What the keys are for

They are not how the zone is found. The zone is found by the argument, because `config.yml` lives
inside the zone and cannot bootstrap its own location.

What they state is the zone's own depth. Stripping `<docs_root>/<plan_zone>` from the tail of the
given directory names the project root exactly, at any depth and under any documentation-directory
name. That root is what an `Amends` path resolves against; see
[Host integration](../explanation/host-integration.md).

## Diagnostics

| Condition                                            | Class   | Effect                                    |
| ---------------------------------------------------- | ------- | ----------------------------------------- |
| the declared suffix does not end the given directory | failure | exits non-zero, naming both values        |
| the file is absent                                   | warning | the root is guessed two levels up         |
| a key is missing or malformed                        | failure | reported by the schema, not by the linter |

The absent-file case is deliberately a warning rather than a failure. Making the file mandatory to
the linter is a separate decision, recorded as
[ADR-0009](../decisions/ADR-0009-the-config-file-is-required.md) and not yet taken. Until it is, a
record written before the keys existed keeps working, and the guess is announced rather than made
silently.

## What reads it

Today, only the project-root computation. `iteration` is read by nothing that ships in this build:
it is the anchor a velocity view needs, and that view is
[a story](../plan/stories/012-plan-velocity.md), not a command. It is validated now so that a
record written today is already correct when the view arrives.
