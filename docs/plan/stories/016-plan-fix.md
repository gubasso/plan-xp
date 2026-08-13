# 016 — `plan fix`, and the Reduction to One Command

## Goal

The rank repair the linter already performs becomes a verb, and `bin/` finally ships one command.

## Example

```console
$ plan fix
todo.yml: reordered 2 entries
closed.yml: unchanged

$ plan --help
usage: plan [--help] [--version] <command> [<args>]
```

Today the repair is reachable only as `check-plan --rank-fix`, and two programs sit on PATH.

## Core

`fix` is the one verb in the program that writes, and it changes none of the writer's four
guarantees: deterministic, identity-preserving on legal input, idempotent, and non-canonical.

## In scope

- `fix` exposes the existing repair. No new ordering behaviour.
- `--rank-slots` finds its verb name here, being the last capability without one.
- `bin/check-plan` is removed, because every capability it exposed is now reachable as a verb.
- The reduction is announced in the changelog and in the man page.
- No alias is kept. Nothing outside this repository depends on the old name.

## Out of scope

- Changing what the writer does. Only the name it is reached by changes.
- Invoking `fix` from any hook. Validation must remain falsifiable.
- Moving an entry between lanes. Lane membership is a human decision.

## Governed by

- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — the four guarantees, and the rule
  that no hook invokes the writer.
- `docs/decisions/ADR-0008-the-plan-program-exposes-one-command.md` — the reduction happens when
  every capability is a verb, and not before.
- `docs/explanation/command-surface.md` — the boundary paragraph this story deletes.
- `docs/explanation/validation.md` — what the writer refuses to do, which must survive the rename.

## Amends

- `docs/explanation/command-surface.md` — `bin/` carries one file, and the boundary paragraph goes.
- `docs/reference/diagnostics.md` — the modes table names verbs rather than two programs.
- `man/plan.1.scd` — the `check-plan` section is folded into the verb list.
- `README.md` — the validation example uses the verb.
- `justfile` — the gates call the verb.
- `.pre-commit-config.yaml` — the hooks call the verb.
- `completions/plan.bash` — one command to complete.

## Acceptance

- `fix` performs the identical repair the old flag did — `plan_fix::matches_legacy_output`.
- Legal input comes out byte-identical — `plan_fix::identity`.
- A second run has nothing left to do — `plan_fix::idempotent`.
- A cyclic graph exits non-zero and writes nothing — `plan_fix::cycle_writes_nothing`.
- `bin/` contains exactly one file — `plan_cli::one_command`.
- No document or config references `check-plan` — `rg 'check-plan'` returns nothing outside history.

## Tasks

- [ ] Move the repair behind the verb and give `--rank-slots` its name.
- [ ] Delete `bin/check-plan` and sweep every reference.
- [ ] Update the hooks, the justfile, the man page, and the completion.
- [ ] Re-point the whole bats suite at the verb.
- [ ] Sweep the scaffold payload, whose gate placeholders resolve to the old name until this story
      changes what they resolve to. `plan::init::gate` in `libexec/commands/cmd_init.sh` is where the
      two names are chosen, and `method::the_gate_it_names_is_the_gate_this_build_ships` is the case
      that must change with them.

## Rabbit holes

- Keeping a deprecated alias out of politeness — escape: nothing depends on the name.
- Changing the ordering while the file is open — escape: this story renames, and the guarantees are
  what the suite proves.

## Done when

Every capability is a verb, `bin/` holds one file, and the writer's four guarantees are proven
against the verb rather than against the removed program.

## Revisions

None.
