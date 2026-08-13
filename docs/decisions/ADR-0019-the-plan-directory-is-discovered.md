# ADR-0019: The plan directory is discovered, and an argument only overrides it

## Context and Problem Statement

Every verb takes the zone as a positional argument, so the everyday invocation is
`plan board docs/plan` — a path the caller retypes to name the only zone the project has. ADR-0018
puts a config at the project root, which makes that path derivable.

## Considered Options

- Keep the positional argument required on every verb.
- Add a `--plan-dir` flag alongside the positional.
- Discover the zone, and keep the positional as an override.

## Decision Outcome

Chosen option: discovery, with the positional retained as an override.

A verb given no directory walks up from the working directory to the first `.plan-xp.yml` and joins
its `plan_dir`. A verb given a directory walks up from that directory instead, so one mechanism
serves both cases and a foreign zone is reached by naming it.

The override is not optional to keep. This repository holds two zones — its own record and the
worked example — and pre-commit passes paths rather than relying on a working directory.

A flag was rejected because the positional already does that job, and a program offering both asks
the same question twice.

Exit codes split on what failed. Finding no config is a usage error, exit 2: nothing was named and
nothing was found, so there is no record to judge. A config found but incomplete, or a directory that
disagrees with the declared `plan_dir`, is a check that did not hold, exit 1.

## Consequences

- Good: the common invocation is the verb alone, and the argument survives for the cases that
  genuinely name another zone.
- Bad: a verb's result now depends on the working directory, so a caller standing somewhere
  unexpected gets a different zone or an error rather than the same answer everywhere.

## Status

Proposed
