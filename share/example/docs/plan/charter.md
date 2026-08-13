# example-project — Charter

## What this is for

A session service whose sessions survive the machine they run on, used here as a
worked example of a plan zone rather than as a real product.

## Pillars

- A session is recoverable without a human reissuing it.
- Nothing readable at rest is ever a credential.
- A behaviour that ships has a durable document stating it in the present tense.

## No-gos

- No cross-region replication of session state.
- No change to a session identifier a caller already holds.

## Iteration

Two weeks. The cadence is stated here for a reader and in `.plan-xp.yml` for a
tool; changing it restarts the velocity series.
