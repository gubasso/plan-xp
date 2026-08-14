# ADR-0024: A transition journal is one append-only stream per entry

## Context and Problem Statement

ADR-0023 puts the events in the plan zone, which leaves their shape open. Whatever holds them is
written by every lane move on every branch, so the question is decided by what happens when two
branches merge.

## Considered Options

- One shared log file for the whole record.
- One append-only stream per entry.
- The events embedded in the lane entry that moved.

## Decision Outcome

Chosen option: one append-only stream per entry.

The arithmetic decides it. A single shared file takes an append at its end from every concurrent
transition, so any two branches that each moved anything conflict — on unrelated work, in a file no
person wrote, repeatedly. Per-entry streams conflict only when two branches moved the same entry, and
that is precisely the case where a person should look, because the two branches disagree about where
one piece of work is.

Embedding the events in the lane entry was rejected for the reason ADR-0022 rejects a timestamp
field, and worse: an entry block relocates on every rank repair, so an embedded log would be rewritten
by a repair that has nothing to do with it.

towncrier reaches the same conclusion for the same two reasons, rejecting both reading git history
and appending to one shared file ([towncrier](https://github.com/twisted/towncrier)). Its news
fragments are one file per change, and the merge behaviour is why.

Append-only is what makes the stream readable with the tools the linter already has: the last line is
the current lane, and a whole-record invariant compares it against the lane file.

## Consequences

- Good: a merge conflict means two branches disagree about one entry, which is worth a person.
- Bad: the zone accumulates one small file per entry, and a reader who wants the whole timeline reads
  many files rather than one.

## Status

Accepted
