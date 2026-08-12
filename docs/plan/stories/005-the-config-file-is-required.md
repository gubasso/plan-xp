# 005 — The Config File Is Required

## Goal

A plan zone that passes `validate` always has a declared project root and a velocity anchor, because
the file carrying both is no longer optional.

## Example

Absence becomes a failure the linter names, rather than a warning every reader works around.

```console
$ check-plan docs/plan
docs/plan/config.yml: required file is absent — the project root and the iteration anchor are decisions, not facts

$ check-plan docs/plan
docs/plan/config.yml: iteration.length_days is absent
```

Today the file is optional: a record with no config validates, warns, and then guesses a project root
two levels up.

## Core

The gate moves one missing decision from every read path to one failure, and the ownership split is
preserved: the linter owns presence, the schema owns types.

## In scope

- `bin/check-plan` fails when `config.yml` is absent, and when any of `docs_root`, `plan_zone`,
  `iteration.start`, or `iteration.length_days` is absent from it.
- The failure names the field, not only the file, so the reader knows what to write.
- The two-level fallback and its warning are removed with the branch they served.
- The worked example already carries a config; the suite gains a case proving absence fails.
- ADR-0009 moves from `Proposed` to `Accepted`.

## Out of scope

- Type and format checking. The schema already owns the enum, the date format, and the path
  patterns, and reimplementing them in bash would put one rule in two places.
- A `--no-config` escape hatch. An optional requirement is the state this story removes.
- Growing the config. A new parameter is a new decision and a new story.

## Governed by

- `docs/decisions/ADR-0009-the-config-file-is-required.md` — the decision this story enacts, and the
  inference it forecloses.
- `docs/decisions/ADR-0007-the-plan-zone-path-is-configuration.md` — the two path keys, and why
  neither may gain a default even as the file becomes required.
- `docs/explanation/validation.md` — the three diagnostic classes, and why a warning is reserved for
  what the writer can repair.
- `docs/explanation/host-integration.md` — what the guessed root gets wrong, which is what this
  story stops tolerating.

## Amends

- `docs/decisions/ADR-0009-the-config-file-is-required.md` — status becomes `Accepted`.
- `docs/reference/config.md` — the diagnostics table: absence is a failure, and the fallback is gone.
- `docs/explanation/host-integration.md` — the paragraph describing the warning and the guess.
- `docs/reference/diagnostics.md` — the warning list loses an entry.

## Acceptance

- An absent `config.yml` fails — `check_plan_config::absent_fails`.
- A config missing any one of the four keys fails, naming the field —
  `check_plan_config::field_absent_fails`.
- No document describes a fallback root — `rg 'guessed two levels up'` returns nothing.

## Tasks

- [ ] Add the presence checks to `bin/check-plan` and remove the fallback branch.
- [ ] Update the two bats cases that assert the warning, so they assert the failure.
- [ ] Sweep the three documents that describe the old behaviour.
- [ ] Move ADR-0009 to `Accepted`.

## Rabbit holes

- Reimplementing the schema's type checks in bash — escape: presence is the linter's half, and the
  schema already owns the rest.
- Keeping the fallback for compatibility — escape: nothing outside this repository has adopted the
  keys yet, so there is no compatibility to keep.

## Done when

`check-plan` fails on an absent or incomplete config, no reader carries an absent-file branch, and no
document describes a guessed project root.

## Revisions

- Inherited from draft id 015. Its scope grew: the draft required only the iteration anchor, and the
  two path keys did not exist when it was written.
