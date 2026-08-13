# ADR-0020: The scaffold writes only what it creates

## Context and Problem Statement

Adoption is a documented sequence of copies and edits, and a sequence a person transcribes is a
sequence a person gets wrong. Automating it puts a writer inside someone else's repository, where the
files that most want editing — the agent file, the pre-commit config — are the ones the project
already owns.

## Considered Options

- Leave adoption manual and keep the program read-only.
- Scaffold, and merge into the host files that need entries.
- Scaffold create-only, and print what belongs in a host-owned file.

## Decision Outcome

Chosen option: scaffold create-only.

A path is written only when it does not exist. An existing one is reported and left byte-identical,
so a second run over a complete zone writes nothing, and a run over a partial one fills exactly the
gaps. There is no `--force`: a charter someone wrote is not recoverable through this tool, and `rm`
plus a re-run is the deliberate escape.

Four guarantees replace the four ADR-0004 gives the repairing writer, which were written for a file
that already existed. Deterministic: the same answers over the same tree produce the same bytes.
Payload fidelity: every emitted file is byte-identical to its source but for an enumerated
substitution set. Create-only, as above. Additive: nothing is deleted and nothing is rewritten, so
the only delta is new paths. A fifth is needed because there is no input document to be
identity-preserving about — preflight: every destination and precondition is checked before the first
byte, so a refused run leaves no half-zone.

Merging was rejected on the runtime. The linter is bash, coreutils, grep, sed, and awk so that it
drops into any Unix host, and a tool that reads only a canonical subset cannot honestly rewrite an
arbitrary host config. The correct hook set is not knowable at scaffold time either, because the epic
hook must not exist before an epic does.

The path a project must declare is asked or passed, never defaulted.

## Consequences

- Good: the scaffold cannot destroy anything, so it needs no confirmation and no backup.
- Bad: two steps of adoption stay manual, and a printed fragment is a step a reader can skip.

## Status

Accepted
