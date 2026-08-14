# plan-xp

A plan zone you can validate, for a project whose docs you own.

plan-xp is two things that ship together. It is a planning method — bounded
stories, points that count judgment, five lanes, epics, and a record that a
machine can check — and it is the tooling that proves a project's record obeys
it. The method without the tooling is advice; the tooling without the method is a
linter for a format nobody explained.

## What it assumes about your project, and what it does not

It assumes your project has a documentation directory. That is the whole
requirement.

It does not assume how that directory is organised. A story names the sources its
work session must load and the documents that work must leave changed; whether
those are decision records, reference pages, RFCs, or plain notes is your
project's choice, made by the people and agents who know it. The only thing
validated is that a named path resolves. A project already running a
documentation method gets a closer fit, and none is required.

## Install

```bash
nix run github:gubasso/plan-xp -- help          # try it without installing
nix profile install github:gubasso/plan-xp      # install with Nix
./install.sh                                    # install without Nix
```

`./install.sh` installs system-wide as root and under `$HOME/.local` otherwise;
`PREFIX` overrides both, and `DESTDIR` stages either into an empty tree, which is
the path a packaging recipe takes. It writes a manifest, and `./uninstall.sh`
removes exactly what the manifest names.

## What this build ships

`plan` is the command. `plan help` lists the verbs this build carries and, under
its own heading, the verbs it does not — every one of those is a story in
[this project's own plan record](./docs/plan/), not a missing feature.

`plan init` scaffolds a zone into a project that has none, writing only paths it creates.

```bash
plan next          # what to start, in one parseable line
plan validate      # is the record coherent
```

Neither takes a path here, and neither needs one: the zone is found by walking up
to `.plan-xp.yml`, so a verb runs from anywhere inside a project, and naming a
directory reaches another project's zone.

The rank repair is a verb too. Underneath both it and `plan validate` is one
dependency-free cross-file linter needing bash, coreutils, grep, sed, and awk, so
the gate a hook calls and the gate a person calls are one implementation:

```bash
plan fix --slots docs/plan  # report the legal candidates per position
plan fix docs/plan    # the one mode that writes
```

## Documentation

[`docs/`](./docs/) is organised by reader need.

- [Adopting plan-xp](./docs/guides/adopting-plan-xp.md) — the sequence that puts
  a plan zone in your project.
- [Wiring your project's documents](./docs/guides/wiring-your-project-docs.md) —
  how a story references what your project already has.
- [The plan record](./docs/explanation/plan-record.md) — how the record fits
  together and why.
- [Host integration](./docs/explanation/host-integration.md) — the contract
  binding a plan zone to the project that owns it.
- [Config](./docs/reference/config.md), [lane entry](./docs/reference/lane-entry.md),
  [story and epic headings](./docs/reference/story-headings.md) — the exact
  fields.
- [Decisions](./docs/decisions/) — why the project is shaped this way.

[`share/example/`](./share/example/) is a worked project you can run the linter
against directly.

## Development

```bash
just            # list the recipes
just check      # format, lint, and run every gate CI runs
```

Every recipe runs inside the pinned Nix devShell, so a local run and a CI run
use the same toolchain; `.envrc` carries `use flake`, and `direnv allow` enters
that shell on `cd`. [`AGENTS.md`](./AGENTS.md) states the rules a change has to
meet.

## License

Dual-licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](./LICENSE-APACHE))
- MIT license ([LICENSE-MIT](./LICENSE-MIT))

at your option. This covers the documentation as well as the code: the method and
the tool are one deliverable, and splitting their licenses would make quoting a
rule into a licensing question.
