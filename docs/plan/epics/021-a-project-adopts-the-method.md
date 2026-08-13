# 021 — A Project Adopts the Method in One Command

## Goal

A project that has never heard of plan-xp ends up with a validated record and the method attached to
it, from one command and one answer, without a person transcribing a guide.

## Example

Today adoption is eight manual steps: read the guide, decide two paths, copy seven files, edit two of
them, write a story, wire two hooks, and prove the gate fires.

```console
$ cd my-great-project
$ plan init
where does the plan zone go, relative to this directory? (for example, docs/plan): docs/plan
wrote  .plan-xp.yml
wrote  docs/plan/  charter, open questions, README, method, 5 lanes, stories/
self-check: ok

$ check-plan docs/plan
$ echo $?
0
```

An agent opening `docs/plan/` reads the method beside the record and writes a story that passes the
gate on the first attempt.

## Core

Adoption produces a record that validates, and a method a reader can act on without leaving the
project. Everything written is a path plan-xp created; a file the host already owns is read at most,
and reported, never changed.

## Out of scope

- A default for `plan_dir`. The question is asked or the flag is passed; a value guessed on a
  project's behalf is a value nobody can be wrong about.
- Merging into a file the host owns. The pre-commit fragment and the agent-file line are printed for
  a person to place, because a tool that can only read a canonical subset cannot honestly rewrite an
  arbitrary host config.
- A copy of the schemas inside the zone. A second copy is a second source of truth that drifts from
  the installed one.
- A template for the host's code, tests, commits, or review process. plan-xp does not own those.
- Overwriting. Nothing here replaces a file that exists, so adoption run twice is adoption run once.
- A first story. What the project builds next is the project's judgment, and an invented story would
  have to be deleted before it could be believed.

## Governed by

- `docs/explanation/host-integration.md` — the one assumption plan-xp makes about a host, and
  therefore the boundary everything written here stays inside.
- `docs/decisions/ADR-0018-the-project-config-declares-the-plan-directory.md` — the root file and the
  one key adoption has to produce.
- `docs/decisions/ADR-0020-the-scaffold-writes-only-what-it-creates.md` — the guarantees a creating
  writer carries, and why the repairing writer's are not the same four.
- `docs/decisions/ADR-0021-the-method-travels-with-the-zone.md` — why the method ships into the host
  rather than being linked from it.
- `docs/reference/plan-zone-layout.md` — what a zone holds, and what is created only when it is
  earned.

## Amends

- `docs/guides/adopting-plan-xp.md` — the sequence becomes one command and the two steps a person
  still places by hand.
- `docs/explanation/command-surface.md` — the program gains a verb that writes outside the record.

## Done when

A project with a documentation directory reaches a zone that `check-plan` accepts, from one command
in a non-interactive invocation and from one answer in an interactive one; a second run over that
project writes nothing and exits zero; every path the command wrote is one it created; and a test
proves the whole sequence from an installation rather than from this checkout.

## Revisions

None.
