# ADR-0028: A derived plan may be written to the user cache and is never authoritative

## Context and Problem Statement

An agent session that is handed a path rather than a pipe still needs the resolved plan. Writing it
anywhere meets two standing refusals: `docs/plan/charter.md` forbids a second store of anything the
record, the filesystem, or repository history already holds, and epic 022 rejects a per-user store
because a clone would not receive it, CI could not reproduce a measurement from it, and two people
would hold different histories of one project.

## Considered Options

- Write the plan into the plan zone, committed with the record.
- Write it under the user cache directory, on request.
- Emit only on stdout and let the caller redirect.

## Decision Outcome

Chosen option: the user cache directory, behind an explicit flag.

A file in the plan zone is precisely the second store the charter names — a rendering of the lane
files, committed beside them, wrong the moment either changes. Stdout alone was rejected as
insufficient rather than wrong: a caller that can redirect should, and this exists for the one that
cannot.

Epic 022's rejection is not weakened, because what it forbids is a validation fact living per-user.
Four properties separate this from such a store, and each is gated rather than asserted: the file is
rewritten on every call, it is read back by no verb, it is required by no check, and it appears in no
commit. Together they mean a contributor who never produces one loses no capability, and two caches
cannot disagree about anything, because neither is ever read.

## Consequences

- Good: an agent that cannot take a pipe still receives the plan, without the record gaining a file.
- Bad: a stale rendering sits on disk where a person may read it and believe it. Nothing prevents
  that except the four properties, which is why each is a test rather than a sentence.

## Status

Accepted
