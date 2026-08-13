# 017 — The Plan Directory Is Discovered

## Goal

A verb run anywhere inside a project reads that project's plan without being told where it is.

## Example

```console
$ cd src/parser && plan next
003  Share the Record Parser  1pt  docs/plan/stories/003-share-the-record-parser.md

$ plan validate share/example/docs/plan
ok: 6 stories, 1 epic, 1 open question

$ cd /tmp && plan next
plan: no .plan-xp.yml found from /tmp upward; name a plan directory or run inside a project
$ echo $?
2
```

Today every verb requires the directory, so the everyday call retypes the path to the only zone the
project has.

## Core

One resolution for every verb, in the frame rather than in each of them: walk up to the config, join
its `plan_dir`. A directory given on the command line changes where the walk starts and nothing else.

## In scope

- The plan directory becomes optional on every verb the build carries.
- With no directory, the walk starts at the working directory; with one, it starts there instead.
- Finding no config is a usage error at exit 2, distinct from a record that fails a check at exit 1.
- The diagnostic names the directory the walk started from, so the reader can see why it found
  nothing.
- `completions/plan.bash` still completes a directory, because the argument remains.

## Out of scope

- A `--plan-dir` flag. The positional already asks that question, and a program asking it twice is
  the thing this story is trying not to be.
- An environment variable naming the zone. A third way to say one thing.
- Removing the positional. Two zones live in this repository and pre-commit passes paths.
- Discovering more than one zone, or choosing between several. The config declares one.

## Governed by

- `docs/decisions/ADR-0019-the-plan-directory-is-discovered.md` — the walk, the override, why the
  flag was rejected, and the exit-code split.
- `docs/decisions/ADR-0018-the-project-config-declares-the-plan-directory.md` — the file the walk
  looks for, and the key it joins.
- `docs/explanation/command-surface.md` — the frame that resolves this once for every verb, and the
  three exit codes as interface.

## Amends

- `docs/explanation/command-surface.md` — the frame paragraph, and where the plan directory is
  resolved.
- `docs/reference/diagnostics.md` — the modes table, and the new usage error.
- `docs/guides/adopting-plan-xp.md` — the first invocation an adopter runs.
- `man/plan.1.scd` — the synopsis, and the argument's description.
- `completions/plan.bash` — the argument is optional.

## Acceptance

- A verb with no argument resolves the zone from a nested subdirectory — `plan_resolve::walks_up`.
- A verb given a directory uses it and ignores the working directory —
  `plan_resolve::argument_overrides`.
- Outside any project a verb exits 2 and names the starting directory —
  `plan_resolve::no_config_is_usage_error`.
- The worked example is reachable by naming it from the repository root —
  `plan_resolve::foreign_zone`.
- A record that fails a check still exits 1, not 2 — `plan_resolve::failure_is_not_usage`.

## Tasks

- [ ] Implement the walk once in `lib/core.sh`, ahead of dispatch.
- [ ] Make the argument optional in every verb the build carries.
- [ ] Write the resolution cases, including one run from a nested directory.
- [ ] Update the synopsis in help, the man page, and the completion.

## Rabbit holes

- Walking up to a `.git` directory instead of the config — escape: a zone in a directory that is not
  a repository would stop resolving.
- Searching downward for a zone when the walk finds nothing — escape: an unbounded scan that
  sometimes guesses right is worse than an error.
- Resolving separately inside each verb because the frame call was awkward — escape: two
  implementations disagree.

## Done when

Every verb runs argument-free from anywhere inside a project, the argument still reaches another
zone, and a missing config exits 2 rather than reporting a broken record.

## Revisions

- The usage diagnostic carries the program's standard `plan: error:` prefix rather than the bare
  `plan:` shown under `Example`. An error reported in a shape no other error uses would be the one
  diagnostic a caller has to special-case.
