# ADR-0015: The project is dual-licensed MIT or Apache-2.0, prose included

## Context and Problem Statement

This project ships executable scripts and the documentation that specifies them. The two are one
deliverable, and a licence has to cover both. The method's prose originated in a knowledge base
licensed CC-BY-4.0, which is a documentation licence and the wrong instrument for a program.

## Considered Options

- CC-BY-4.0 throughout, as the prose arrived under.
- A code licence for the program and CC-BY-4.0 for `docs/`.
- Dual MIT or Apache-2.0 for the whole project, at the user's option.

## Decision Outcome

Chosen option: dual MIT or Apache-2.0, covering the documentation as well as the code.

Dual licensing is the ordinary arrangement for a tool intended to be embedded: MIT is maximally
permissive and widely understood, and Apache-2.0 adds an explicit patent grant that some adopters
require. Offering both lets a consumer take whichever their policy already allows.

Splitting the licence by directory was rejected. The method and the tool are one deliverable, and a
split would make quoting a rule from `docs/` into a licensing question — which is exactly the friction
a method wants least, since a method spreads by being quoted.

CC-BY-4.0 throughout was rejected because it is not a software licence and says nothing useful about
patents, warranty, or linking.

The consequence is deliberate: the prose is licensed under a code licence. That is legal, it is
simpler than a third licence, and CC-BY's attribution requirement is preserved in substance by both
alternatives.

## Consequences

- Good: one licensing answer for the whole repository, and both files are ones adopters already have
  policies for.
- Bad: two `LICENSE-*` files rather than one, and a downstream that expected CC-BY on the prose has
  to notice the change.

## Status

Accepted
