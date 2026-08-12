# ADR-0008: The program exposes one command, and every capability is a verb

## Context and Problem Statement

The record supports several capabilities: validation, repair, and a set of views over the same
parsed data. Shipping one executable per capability puts a growing set of names on a shared PATH, and
the answer to which program does what becomes a matter of history rather than reason.

## Considered Options

- One executable per capability.
- One command with verbs, plus aliases for the older names.
- One command, `plan`, with every capability as a verb.

## Decision Outcome

Chosen option: one command, `plan`, with every capability as a verb.

The entry point is a thin shim that resolves its own location, binds the library and command
directories, and dispatches. Verb files are sourced only when their verb runs, so startup cost stays
flat and a syntax error in one verb cannot break the others. The shipped verb list is read from the
filesystem, so help can never advertise a verb the build does not carry.

`bin/` carries a second file today. Record validation ships as `check-plan`, and it stays a separate
program until the repair capability becomes a verb. The reduction happens then and not before:
shipping it earlier would leave the documented repair unreachable in between.

Wrapping the linter as `plan validate` ahead of the verb frame was rejected. The frame is a story
with its own acceptance, and a frame designed by whatever the first wrapper happened to need is a
frame nobody chose.

Aliases were rejected because nothing outside this project depends on any older name.

## Consequences

- Good: one command to install, document, and teach, and a verb list that reads as the program's
  capabilities.
- Bad: two files on PATH until the reduction lands, and `--rank-slots` has no obvious verb yet.

## Status

Accepted
