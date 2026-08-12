# ADR-0003: A story is a diff, a durable document is a state

## Context and Problem Statement

A closed story describes behaviour that now exists. If readers go to closed stories to learn what a
system does, they reconstruct the present from a pile of diffs, and every story that changed the same
behaviour contradicts the ones before it.

## Considered Options

- Let closed stories serve as the record of current behaviour.
- Rewrite closed stories in the present tense as behaviour changes.
- Transfer acceptance assertions into a durable document, and freeze the story.

## Decision Outcome

Chosen option: transfer, and freeze.

A story is future-facing and disposable as live guidance: it says what will be different and keeps
the agreement made for that change. A durable document is present tense: it says what the system does
now.

In the same commit as the behaviour, the story's acceptance assertions are rewritten in the present
tense into the document the story's `Amends` section named. The story keeps its original acceptance
as history, and later stories change the live document without rewriting earlier stories.

Rewriting closed stories was rejected because it destroys the record of what was actually agreed, at
the time, which is the one thing a closed story is uniquely good for.

Deliberately unspecified: what kind of document receives the assertion. That is the host project's
choice; see ADR-0007.

Durable documents carry no inverse list of stories. Repository history already connects a line to the
commit and story id that produced it.

## Consequences

- Good: one place states current behaviour, and history stays honest.
- Bad: the transfer is manual and no gate can see it, so it is the failure mode this method is most
  exposed to.

## Status

Accepted
