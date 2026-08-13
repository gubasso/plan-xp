# ADR-0018: The project config sits at the project root and declares the plan directory

## Context and Problem Statement

ADR-0006 puts the config inside the zone, and ADR-0007 derives the project root by stripping
`<docs_root>/<plan_zone>` from the tail of the directory the caller names. The zone path is therefore
an input every invocation must carry, and the two path keys exist only to answer, by inference, a
question the caller already answered.

Both keys serve exactly one consumer: the project root an outbound reference resolves against.

## Considered Options

- Keep the config in the zone, with the two keys deriving the root upward.
- Keep the config in the zone and add a separate root marker file beside it.
- Move the config to the project root and declare the zone downward, with one key.

## Decision Outcome

Chosen option: the config is `.plan-xp.yml` at the project root, and it declares `plan_dir`.

The project root is the directory holding the file, so no derivation remains. `plan_dir` is that
root's path to the zone, at any depth and under any name, and `docs_root` goes with the inference it
served — a project no longer names a documentation directory in order to say where its plan lives.

ADR-0007's substance carries forward. `plan_dir` has no default, because a default would be the tool
asserting a layout on a project's behalf. Nothing is asserted about what an outbound reference names;
the only gate stays that the path is relative and resolves.

A second marker file was rejected: two files stating one location is the shape that lets them
disagree.

The name is hidden and carries the product rather than the command, because `plan.yml` at a project
root reads as a plan document in a repository whose subject is plans.

## Consequences

- Good: one key instead of two, a root that is known rather than inferred, and a stale path that
  fails as a directory that does not exist rather than as a suffix that does not match.
- Bad: every adopter moves and rewrites a file, and the zone no longer carries the config a reader
  looking at the record would find there.

## Status

Proposed
