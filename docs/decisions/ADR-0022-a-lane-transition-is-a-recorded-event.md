# ADR-0022: A lane transition is stated by the record, and git only witnesses it

## Context and Problem Statement

Cycle time, dwell, and rework all need to know when an entry changed lane. The lane files hold where
an entry is now and not when it arrived, so either the record gains that fact or a reader derives it
from repository history.

## Considered Options

- Derive each transition from commit metadata, one commit per lane change.
- State each transition in the record, as an event the tool writes.
- Store a transition timestamp field on the lane entry.

## Decision Outcome

Chosen option: the record states the transition; git witnesses it.

The git-derived option fails three independent ways. A commit-per-transition workflow cannot be
enforced — `pre-commit` is bypassed by `--no-verify`, and a server-side hook requires owning every
receiving server. A squash merge collapses `todo`, `doing`, `review`, `doing`, `review` into one diff
reading `todo` to `review`, and no parser can recover the round trip. And requiring a git practice of
an adopting project is a larger assumption than `docs/explanation/host-integration.md` permits, which
allows exactly one: that a documentation directory exists.

The precedent is consistent. Fossil keeps its tickets in the same repository as the source and stamps
each change artifact with its own timestamp, replaying them in timestamp order rather than check-in
order ([bug theory](https://fossil-scm.org/home/doc/tip/www/bugtheory.wiki)). git-bug makes `Time()`
part of its operation interface, so an operation carries when it happened rather than reading it off
the enclosing commit ([git-bug](https://github.com/git-bug/git-bug)).

A scalar field on the entry was rejected because it cannot hold a repeated `doing` to `review` round
trip, and Taskwarrior is the worked example: its single-valued `entry`, `start`, and `end` fields
need a separate log to accumulate active time
([task format](https://github.com/GothenburgBitFactory/taskwarrior/blob/develop/doc/devel/rfcs/task.md)).

## Consequences

- Good: the measures survive a squash, a rebase, and a `--depth 1` clone.
- Bad: the record can disagree with what happened, so a gate has to hold the two sides in agreement.

## Status

Accepted
