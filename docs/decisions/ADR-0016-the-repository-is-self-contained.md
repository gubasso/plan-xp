# ADR-0016: A clone plus the pinned devShell is everything a contributor needs

## Context and Problem Statement

This project is written alongside a personal knowledge base, and its conventions are drawn from that
base. A rule read there can be applied here in two ways: restated in this repository, or referenced
across the boundary. The second is cheaper to write and leaves a contributor holding a document that
points at something they cannot open.

The same question applies to tooling. A gate that resolves its binary from whatever the maintainer
happens to have installed passes here and fails on a clean machine, and it fails at the moment
someone else first tries to contribute.

## Considered Options

- Reference the external material where it applies, and expect a reader to have access.
- Restate the borrowed rule here, and treat the external location as a citation.
- Vendor the external material into this repository.

## Decision Outcome

Chosen option: restate the rule here and let the link stay a citation.

Borrowed knowledge arrives with the change that uses it, as a document, a decision record, or a
comment. The external location may be named as provenance; nothing may require reading it. The test
is a clone onto a clean machine: if the work cannot proceed without fetching something this
repository does not carry or pin, the dependency is load-bearing and the rule is broken.

The same test governs tooling, which is where it has teeth. Every `language: system` hook needs a
named provider in the devShell, because such a hook resolves off the ambient `PATH` and gets no
environment of its own. A tool absent from `flake.nix` and present in the maintainer's profile is
indistinguishable from a working gate until someone else runs it.

Vendoring was rejected because it makes this repository the owner of text it did not write and
cannot maintain, which is a worse coupling than the one it removes.

## Consequences

- Good: a clone and `nix develop` are sufficient; no gate passes by accident of the local profile.
- Bad: a rule that lives in two places can drift, and the restatement costs real words each time.

## Status

Accepted
