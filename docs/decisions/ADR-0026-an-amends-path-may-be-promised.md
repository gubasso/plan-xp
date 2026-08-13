# ADR-0026: An `Amends` path may be promised rather than resolved

## Context and Problem Statement

`Amends` names the documents a story must leave changed, and the linter proves every path resolves.
A story is written into the backlog and gated there weeks before its work runs, so a document the
work will create cannot be on disk when the entry is committed. An entry that promises a new
subsystem page fails a gate for doing exactly what the method asks of it.

## Considered Options

- Keep the check and forbid naming a document that does not exist.
- Require the promised document to be created stubbed, in the same change as the story.
- Exempt a path whose assertion opens with `new:`.

## Decision Outcome

Chosen option: exempt a path whose assertion opens with `new:`.

The marker is the story's own statement that the document is an outcome rather than an input, which
is a distinction only the author holds and no tool can recover from the path. The exemption covers
the whole life of the entry, before the work and after it, because a closed story keeps the
agreement it made and must not start failing the gate on the day its promise is kept.

The shape rules are untouched. An absolute path and a path with a `.` or `..` segment are rejected
whether or not the marker is present: those are decidable from the string alone, and a marker that
suspended them would turn the check off rather than defer it.

Forbidding the promise was rejected because it removes the method's ability to say where behaviour
will be documented, which is what `Amends` exists for. The stub was rejected because a file created
to satisfy a linter has nothing in it, and a tree of empty pages is worse than a path a reader can
read as a promise.

## Consequences

- Good: an entry can name its outcome documents, so the plan states where behaviour will land rather
  than deferring that until the work starts.
- Bad: a fifth thing the linter cannot see. Nothing catches a promise nobody kept, or a marker on a
  document that was there all along, and both are review responsibilities.

## Status

Accepted
