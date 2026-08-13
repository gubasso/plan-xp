# 020 — The Adoption Journey Is Gated

## Goal

The sequence a reader is told to follow — install, scaffold, write, validate, ask what is next — is
proven by a test rather than asserted by a guide.

## Example

One case walks the whole journey against an installation, not against this checkout.

```console
$ bats test/journey.bats
 ✓ journey: an installed plan is the one on PATH
 ✓ journey: init produces a zone the linter accepts
 ✓ journey: a story written as the method teaches passes the gate
 ✓ journey: next names that story
 ✓ journey: the journey wrote nothing into the checkout
 ✓ journey: uninstall leaves the adopting project untouched
```

Today every leg is covered alone and the seam between them is not: `install.bats` proves the
installer is symmetric, `plan_cli.bats` proves the frame dispatches, and nothing proves an installed
build can carry a stranger's project from nothing to a validated record.

## Core

The journey runs against `$PREFIX/bin`, from an install performed by the case, and asserts the
checkout is unchanged when it ends. A test that silently exercised the checkout would prove the one
thing this story exists to rule out.

## In scope

- `test/journey.bats`, installing once per file into `BATS_FILE_TMPDIR` with `PREFIX` set and
  `DESTDIR` unset, and building a fresh host per case in `BATS_TEST_TMPDIR`.
- The legs, in order: install; `command -v plan` resolves inside the temp prefix; `plan init`; the
  emitted set matches the installed payload, discovered rather than enumerated; the gate; a story
  written the way the emitted method teaches; the gate again; `plan next` naming that story.
- An assertion that `git status --porcelain` in the checkout is empty, which is the only thing in the
  suite that would catch a writer escaping its sandbox.
- An uninstall leg asserting the adopting project is untouched by it.
- The hook and the `just test` arm that make the file part of what CI runs.

## Out of scope

- Running pre-commit inside the temporary project. That is a different gate with a cache and a
  network, and the shape hooks are already proven by `heading_shapes.bats`.
- A git repository in the temporary project. `check-plan` needs none, and creating one adds a
  variable the journey does not exercise.
- `DESTDIR`. A staged manifest records unstaged paths, so a symmetric uninstall would have to be
  handed the same stage; `PREFIX` alone removes the coupling. `install.bats` already covers staging.
- Driving the interactive prompt. 018 gates the refusal without a terminal, and a pty would put
  another tool in the devShell to exercise a five-line read loop.
- Nix. A case that shelled into the flake would need the network and a writable store.

## Governed by

- `docs/decisions/ADR-0017-the-installer-scripts-own-the-install-layout.md` — the layout the journey
  installs into, and why `PREFIX` is the parameter it varies.
- `docs/decisions/ADR-0016-the-repository-is-self-contained.md` — a clone plus the devShell is
  everything, which is what makes this journey runnable in CI at all.
- `docs/explanation/command-surface.md` — the two layouts the entry point resolves between, and why
  the installed one is the one under test.
- `docs/guides/adopting-plan-xp.md` — the sequence this case is the proof of.

## Amends

- `docs/guides/adopting-plan-xp.md` — the closing step names the test that proves the sequence rather
  than asking a reader to break a file to trust it.
- `justfile` — `test` gains the journey arm.
- `.pre-commit-config.yaml` — the bats hook selects the new file.

## Acceptance

- `plan` resolves inside the temporary prefix before any behaviour is driven —
  `journey::the_installed_plan_is_on_path`.
- `plan init` in an empty project produces a zone the linter accepts —
  `journey::init_produces_a_valid_zone`.
- Every member of the installed payload is emitted — `journey::the_payload_arrives_whole`.
- A story written as the emitted method teaches passes the gate — `journey::the_taught_story_passes`.
- `plan next` names that story — `journey::next_names_the_first_story`.
- The checkout has no modified or untracked path when the journey ends —
  `journey::the_checkout_is_untouched`.
- An uninstall removes the prefix and leaves the adopting project whole —
  `journey::uninstall_spares_the_host`.

## Tasks

- [ ] Write `test/journey.bats`.
- [ ] Wire it into `just test` and into the bats hook.
- [ ] Confirm each leg fails when its subject is broken, so no leg is inert.

## Rabbit holes

- A contributor's older plan-xp earlier on `PATH` — escape: assert `command -v plan` resolves into
  the temp prefix, then drive every behaviour by absolute path.
- `bin/plan` taking its checkout branch and finding the payload in the source tree — escape: the same
  assertion. A journey run from the checkout proves nothing about an install.
- Enumerating the expected file set — escape: discover it from the installed payload, the way
  `install.bats` discovers the manifest. An enumeration keeps naming the files it was written with.
- Growing this into a second installer test — escape: symmetry is `install.bats`; this file is the
  seam between install and use.

## Done when

`just test` runs the journey against an installation, every leg has been seen to fail when its
subject is broken, and the adoption guide points at the test instead of asking a reader to trust it.

## Revisions

- The checkout assertion compares `git status --porcelain` against what it held when the file
  started, rather than requiring it to be empty. An empty status is a property of the contributor's
  working tree, not of the journey: pre-commit runs this suite with the change staged, so the strict
  form would fail every commit for a reason the journey did not cause. The escape it exists to close
  — a writer reaching into the checkout — is caught either way.
