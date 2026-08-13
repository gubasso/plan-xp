# ADR-0007: The host layout is configuration, and the host's method is unassumed

## Context and Problem Statement

This method grew inside one repository, where it could assume the host's documentation layout for
free: outbound references resolved against a project root guessed two directories above the zone, and
the documents they named were fixed at reference pages organised by capability. Shipped as a tool,
both assumptions become requirements a consumer never agreed to.

## Considered Options

- Keep the fixed layout and require adopters to match it.
- Add optional keys with sensible defaults.
- Require two path keys with no defaults, and assert nothing about what a reference names.

## Decision Outcome

Chosen option: two required keys, no defaults, and no assumption about document kinds.

`docs_root` is the path from the project root to the project's documentation directory. `plan_zone`
is the path from there to the zone. Together they state the zone's depth, so stripping
`<docs_root>/<plan_zone>` from the tail of the given directory names the project root exactly, at any
depth and under any name.

Neither has a default. A default would be the tool asserting a layout on a project's behalf, and a
guessed root fails as a broken reference rather than as a missing setting.

plan-xp requires only that a host has a documentation directory. Whether an outbound reference names
a decision record, a reference page, an RFC, or a plain note is the host's choice. The only gate is
that the path is relative and resolves. Nor is a reference confined to the docs root: `docs_root`
locates the zone, it is not an allowlist.

Optional keys with defaults were rejected because a default that is usually right is the worst case —
it works until it silently does not.

## Consequences

- Good: a project adopts a planning linter without adopting a documentation methodology.
- Bad: a resolving path proves a file exists and nothing more, so whether the right document was
  named is a review responsibility with no gate behind it.

## Status

Superseded by ADR-0018
