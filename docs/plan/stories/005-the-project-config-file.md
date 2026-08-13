# 005 — The Project Config File

## Goal

A project declares where its plan lives and when its iterations start, in one required file at its
own root, and a zone that passes `validate` always has both.

## Example

```console
$ check-plan docs/plan
.plan-xp.yml: required file is absent — the plan directory and the iteration anchor are decisions, not facts

$ check-plan docs/plan
.plan-xp.yml: iteration.length_days is absent

$ cat .plan-xp.yml
plan_dir: docs/plan
iteration:
  start: "2026-08-17"
  length_days: 14
```

Today the file sits inside the zone, states the zone's depth as two keys so the project root can be
inferred from the tail of the directory given, and is optional — a record with no config validates,
warns, and then guesses a root two levels up.

## Core

The project root is the directory holding the config, so nothing infers it. One path key states where
the zone is, and the ownership split is preserved: the linter owns presence, the schema owns types.

## In scope

- The file is `.plan-xp.yml` at the project root, and `bin/check-plan` finds it by walking up from
  the directory it was given.
- `docs_root` and `plan_zone` collapse into `plan_dir`, the root's path to the zone.
- `bin/check-plan` fails when the file is absent, and when any of `plan_dir`, `iteration.start`, or
  `iteration.length_days` is absent from it.
- The failure names the field, not only the file, so the reader knows what to write.
- A `plan_dir` that does not resolve to the directory being checked is a failure that names both.
- The two-level fallback and its warning are removed with the branch they served.
- The worked example gets its own root config at `share/example/.plan-xp.yml`, so it demonstrates the
  placement as well as the content.
- The scaffold payload's config becomes `share/init/plan-xp.yml` — undotted where it is shipped,
  dotted where it lands — and the two `files:` patterns in `.pre-commit-config.yaml` and the
  `test-schema` arm of the justfile follow it, so 018 inherits a mapping rather than discovering one.
- ADR-0009 and ADR-0018 move from `Proposed` to `Accepted`.

## Out of scope

- Discovering the zone when no directory is given. That is 017; this story only moves the file and
  the keys, and every caller still names a directory.
- Type and format checking. The schema already owns the date format and the path pattern, and
  reimplementing them in bash would put one rule in two places.
- A default for `plan_dir`. A default would be the tool asserting a layout on a project's behalf.
- A `--no-config` escape hatch. An optional requirement is the state this story removes.
- Growing the config. A new parameter is a new decision and a new story.

## Governed by

- `docs/decisions/ADR-0018-the-project-config-declares-the-plan-directory.md` — the file's name, its
  place, the one path key, and why a second marker file was rejected.
- `docs/decisions/ADR-0009-the-config-file-is-required.md` — why absence is a failure rather than a
  warning, and the inference it forecloses.
- `docs/decisions/ADR-0006-plan-parameters-live-in-a-validated-config-file.md` — the schema-validated
  file, and why charter prose is not parsed.
- `docs/explanation/validation.md` — the three diagnostic classes, and why a warning is reserved for
  what the writer can repair.
- `docs/explanation/host-integration.md` — what the guessed root gets wrong, which is what this story
  stops tolerating.

## Amends

- `docs/decisions/ADR-0009-the-config-file-is-required.md` — status becomes `Accepted`.
- `docs/decisions/ADR-0018-the-project-config-declares-the-plan-directory.md` — status becomes
  `Accepted`.
- `share/schema/plan-config.schema.json` — one path property replaces two.
- `share/init/plan-xp.yml` — the payload's config becomes a root file under the new name.
- `docs/reference/config.md` — the key table, and the diagnostics table where absence becomes a
  failure and the fallback is gone.
- `docs/explanation/host-integration.md` — how the project root is established, and the paragraph
  describing the warning and the guess.
- `docs/reference/glossary.md` — the docs root stops being a term the method defines.
- `docs/reference/plan-zone-layout.md` — the zone's path, and the config that no longer sits in it.
- `docs/reference/review-checklist.md` — the item asking whether the two path keys still describe
  reality.
- `docs/guides/adopting-plan-xp.md` — where an adopter writes the file, and what goes in it.
- `docs/guides/gating-heading-shapes.md` — the placeholder built from the two old keys.
- `docs/reference/diagnostics.md` — the warning list loses an entry.
- `docs/plan/README.md` — the sentence describing the two path keys and where the file sits.
- `docs/plan/charter.md` — the file the cadence is stated to, by name.

## Acceptance

- An absent config fails — `check_plan_config::absent_fails`.
- A config missing any one of the three keys fails, naming the field —
  `check_plan_config::field_absent_fails`.
- A `plan_dir` disagreeing with the directory given fails, naming both —
  `check_plan_config::stale_plan_dir_fails`.
- A zone nested at an unusual depth resolves its outbound references — `check_plan_config::deep_zone`.
- No schema, reference page, or guide names `docs_root` —
  `rg docs_root share docs/reference docs/explanation docs/guides` returns nothing.
- No document outside the frozen decision records describes a guessed root —
  `rg 'two levels up' docs/reference docs/explanation docs/guides` returns nothing.

## Tasks

- [ ] Replace the tail-strip derivation in `bin/check-plan` with the upward walk, and remove the
      fallback branch.
- [ ] Collapse the two schema properties into `plan_dir`.
- [ ] Move this project's config and the worked example's config to their roots.
- [ ] Update `write_config` in `test/test_helper/common-setup.bash` and the cases that call it.
- [ ] Sweep the documents named under `Amends`.
- [ ] Move both ADRs to `Accepted`.

## Rabbit holes

- Keeping `docs_root` because a project might want it — escape: it had one consumer, and the root is
  now known rather than derived.
- Reimplementing the schema's type checks in bash — escape: presence is the linter's half, and the
  schema already owns the rest.
- Keeping the old shape for compatibility — escape: nothing outside this repository has adopted the
  keys yet, so there is no compatibility to keep.

## Done when

`check-plan` reads one root config, fails on its absence or an incomplete one, no reader carries an
absent-file branch, and no document describes a guessed project root or a docs root.

## Revisions

None.
