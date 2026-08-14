# ADR-0025: A transition commit is generated from the event, and configured opt-in

## Context and Problem Statement

`plan move` writes three files, and a project that wants one commit per transition would otherwise
stage and describe that change by hand every time. Whether the tool should write that commit, and
what it may assume about a project's conventions, are two questions and the second is the harder one.

## Considered Options

- Always commit, with a message the tool composes.
- Commit when the project configures it, from a fixed message shape.
- Never commit, and leave the whole act to the caller.

## Decision Outcome

Chosen option: commit when configured, from a shape the tool fixes.

Committing unconditionally fails the assumption `docs/explanation/host-integration.md` bounds: a
project may not commit per change, may squash, or may not want a tool touching its history. So the
`commit` block is opt-in, and its absence is not a default — `move` writes the record,
reports what it wrote, and stops. That is the same reason `plan_dir` and the iteration anchor have no
defaults.

The message shape is fixed and the type and scope come from the block. Both halves matter. A
configurable template would make every adopting project's history a different format, and the thing
worth having — a greppable line naming the id, the lanes, and the outcome — is exactly what a
template gives up. A fixed type would assert a convention the project did not choose.

Every token in the message comes from the transition or the entry, so the commit carries no fact the
record does not already hold. There is no body and no trailer: a trailer restating the event would be
a second store of the line the journal already carries.

The project's own hooks run. There is no `--no-verify`, because a generated message that passes only
by skipping verification is one that fails the first time a person writes it by hand.

## Consequences

- Good: a project that wants transition commits gets consistent ones; a project that does not is
  unaffected and unconfigured.
- Bad: two projects that both opt in still differ by type and scope, so the history is greppable
  within a project rather than across them.

## Status

Accepted
