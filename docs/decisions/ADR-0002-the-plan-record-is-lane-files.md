# ADR-0002: The plan record is five lane files

## Context and Problem Statement

Work has to sit somewhere, wait on something, and be ranked. A field on each entry could carry all
three, but then three facts live in one file with nothing keeping them consistent, and every read
needs a query.

## Considered Options

- One file of entries, each carrying `status` and `priority` fields.
- A directory per lane, one file per entry.
- Five YAML files, one per lane, ordered by sequence position.

## Decision Outcome

Chosen option: five lane files — `backlog`, `todo`, `doing`, `review`, `closed` — all present even
when empty.

The file is the lane, so no entry carries `status`. The sequence position is the ranking, so no entry
carries `priority`. Both would be a second store of a fact the record already holds, and a second
store is what drifts.

All five exist even when empty so a reader never has to ask whether a lane is absent or merely
unused. A missing lane file is a failure.

A directory per entry was rejected because a lane move would then be a rename of a directory rather
than a move of a line block, which loses the reviewable diff that makes the record worth having.

## Consequences

- Good: lane membership and ranking are both visible without a tool, and a lane move is a two-file
  diff a reviewer can read.
- Bad: a lane move touches two files rather than one field, and closing a story may also reorder
  `todo.yml`.

## Status

Accepted
