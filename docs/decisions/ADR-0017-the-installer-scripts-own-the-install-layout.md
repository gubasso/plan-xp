# ADR-0017: The installer scripts own the install layout, and `just` is the only task runner

## Context and Problem Statement

Two artifacts derived this project's install layout independently. `Makefile` held GNU-conventional
targets driven by `DESTDIR` and `PREFIX`; `install-common.sh` held the same destinations again for
the installer pair, and wrote the same manifest. They agreed, but only because both were edited by
hand whenever a destination changed. A destination added to one and missed by the other ships a file
under one install path and not the other, and both report success.

`Makefile` also held a second task-runner surface — `build`, `check`, `dist`, `clean` — beside the
`justfile`, so the answer to "how do I build this" depended on which file a reader opened first.

## Considered Options

- Keep both and gate their agreement with a test that stages each and diffs the trees.
- Make `install-common.sh` the sole owner and reduce the `Makefile` to a delegating wrapper.
- Remove the `Makefile` outright; `just` runs tasks, the scripts own the layout.

## Decision Outcome

Chosen option: remove the `Makefile`.

The equivalence gate was written first and works, but it protects a duplication instead of removing
one — two implementations plus a test to keep them honest, where one implementation needs no test at
all. The scripts are the better survivor: they already honour every GNU variable a packager passes,
so `DESTDIR=… PREFIX=/usr ./install.sh` stages exactly what `make install` did, and they carry an
ownership guard, a `--dry-run` uninstall, and a conditional man page that the `Makefile` never had.

A delegating `Makefile` was rejected as a file whose only content is a call to another file.

The cost lands on packagers, who expect `make install` in a source tarball. It is a real cost and
this project accepts it: `DESTDIR` and `PREFIX` still behave exactly as the GNU standards describe,
which is the part a packaging recipe actually depends on.

## Consequences

- Good: one implementation of the layout, so the manifest cannot disagree with what was installed.
- Good: one task runner, so `just --list` is the whole surface.
- Bad: a packager must call `./install.sh` rather than `make install`, against convention.

## Status

Accepted
