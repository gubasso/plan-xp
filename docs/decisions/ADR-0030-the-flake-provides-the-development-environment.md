# ADR-0030: The flake provides the development environment, and nothing else

## Context and Problem Statement

`flake.nix` held three jobs. It pinned the toolchain, it built a package, and it carried a `checks`
derivation that re-ran the schema, shellcheck, shfmt, linter and bats gates by hand — the same gates
the `justfile` and `.pre-commit-config.yaml` already run. Nothing held the two copies in agreement,
and they had drifted: one discovered shell files with `shfmt -f` while the other enumerated them, and
one named every lane file while the other globbed. A file covered by one gate and invisible to the
other reports green from both.

The package was a build recipe for a project that compiles nothing. It copied scripts, rendered a man
page, and then called `./install.sh` — the script a user runs anyway, and the one implementation of
the layout under ADR-0017.

## Considered Options

- Keep the `checks` derivation and gate its agreement with the `justfile` by a test.
- Generate the `checks` derivation from the `justfile`, or the reverse.
- Reduce the flake to `devShells.default`.

## Decision Outcome

Chosen option: reduce the flake to `devShells.default`, because the duplication is worth removing
rather than protecting.

An agreement gate is two implementations plus a test to keep them honest, where one implementation
needs no test at all. This is the argument ADR-0017 already accepted for the install layout, applied
to the gates. Generating one from the other was rejected as a third artifact standing between a
contributor and a command they can read.

What the flake is uniquely good for is the thing ADR-0016 needs from it: a named provider for every
`language: system` hook, so no gate passes by accident of the local profile.

## Consequences

- Good: one place to add a gate, and one place to add the tool it needs.
- Good: a gate a contributor runs locally is the gate CI runs.
- Bad: `nix run` and `nix profile install` are gone; installing means `./install.sh` from a checkout.
- Bad: a consumer tracking this repository by flake reference gets a devShell, not a program.

## Status

Accepted
