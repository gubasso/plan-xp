# ADR-0014: The bats libraries come from the flake, not from git submodules

## Context and Problem Statement

The behavioural suite is bats-core and needs `bats-support`, `bats-assert`, and `bats-file`. The
common convention, and the one the shell-CLI specification this project follows names, is to vendor
each as a git submodule under `test/test_helper/`.

## Considered Options

- Three git submodules, as the specification describes.
- Vendor the three library sources directly in the tree.
- Take them from the pinned nixpkgs, via `bats.withLibraries`.

## Decision Outcome

Chosen option: take them from the flake.

The flake already pins nixpkgs, and `bats.withLibraries` resolves all three from that same pin. A
submodule would be a second pin of one dependency, and two pins of one thing can disagree — at which
point a contributor's checkout and CI run different library versions and the failure looks like a
flaky test.

It also removes the clone-time failure mode entirely: a contributor who forgets
`--recurse-submodules` gets a suite that fails on a missing file rather than one that runs.

Vendoring the sources was rejected for the same reason as the submodule, plus the maintenance of
copied code nobody here owns.

What is not given up: `test/test_helper/common-setup.bash` still exists and still clears git's
repo-local environment with `git rev-parse --local-env-vars`, in the array-safe form, because a
runner that exports those variables would otherwise make an inner git call operate on the outer
repository.

## Consequences

- Good: one pin, one source, and a checkout that works after a plain clone.
- Bad: the suite cannot run outside the devShell without the three libraries installed some other
  way, which is a real cost for a contributor who does not use Nix.

## Status

Accepted
