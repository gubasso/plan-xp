# ADR-0002: A release is gated on version and changelog agreement

## Context and Problem Statement

Two releases shipped with a tag that did not match the manifest, and the
mismatch was found by a user rather than by the pipeline.

## Considered Options

- Check by hand at release time.
- Gate the release on agreement between tag, manifest, and changelog.
- Generate the tag from the manifest and check nothing.

## Decision Outcome

Chosen option: gate the release. The check runs before anything is published,
names the mismatched pair, and names the edit that repairs it.

Generating the tag was rejected because it moves the failure to whoever wrote
the manifest and removes the changelog from the loop entirely.

## Consequences

- Good: a mismatch fails in seconds, in the pipeline, with an actionable message.
- Bad: a release now depends on a changelog entry existing, which is one more
  thing to forget — deliberately, since forgetting it is the failure being
  prevented.

## Status

Accepted
