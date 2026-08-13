# ADR-0006: Parameters a tool needs live in a validated config file

## Context and Problem Statement

Some things a tool needs are not in the record and cannot be derived from it: where the zone sits
inside its project, and the iteration window velocity is summed over. The charter states the cadence
for a reader, but prose is not something a tool can read.

## Considered Options

- Derive everything, and let a tool report rolling windows with no anchor.
- Put the parameters in the charter and parse prose.
- A separate `config.yml` inside the zone, validated by its own schema.

## Decision Outcome

Chosen option: a separate `config.yml`, validated by `plan-config.schema.json`.

The schema sets `additionalProperties: false` at both levels, so an unknown key is a typo rather than
an extension point. The file is inside the zone, which means it cannot be used to locate the zone —
that is the argument's job — and it is where a reader looking at the record will find it.

Parsing the charter was rejected because it makes prose load-bearing: a reworded sentence would break
a tool, and the charter exists to be reworded.

Two facts are therefore stated twice by design — the cadence, in the charter for a reader and here
for a tool. This is the one duplication the method accepts, and it accepts it because the two
audiences need different forms and neither form serves the other.

## Consequences

- Good: a tool has an exact answer, and a malformed one fails at the schema rather than at the tool.
- Bad: the cadence is written in two places and nothing checks that they agree.

## Status

Accepted

Amended by ADR-0018
