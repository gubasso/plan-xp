# Command surface

The shape of the program: what it is, what this build carries, and where the boundary sits.

## One command, capabilities as verbs

`plan` is the command. Every capability is a verb of it, so a consumer learns one name and discovers
the rest from `plan help`.

The alternative — one executable per capability — puts a growing set of names on a shared PATH and
makes the answer to "which program does X" a matter of history rather than reason. The decision is
[ADR-0008](../decisions/ADR-0008-the-plan-program-exposes-one-command.md).

## The frame

```text
bin/plan                        thin shim: resolve location, bind directories, dispatch
lib/helpers.sh                  diagnostics, exit codes, temp state
lib/loader.sh                   source-on-dispatch, one file per verb
lib/core.sh                     global flags and dispatch
libexec/commands/cmd_<verb>.sh  one public function, plan::cmd::<verb>
```

The entry point holds no business logic. It resolves its own path through symlinks, decides between
the checkout layout and the installed layout, sources three libraries, and calls `plan::main`. That
is all it will ever do, so it does not grow when the program does.

Verb files are sourced only when their verb runs. Startup cost stays flat as verbs are added, and a
syntax error in one verb cannot break the others. The filename encodes the function name, and the
loader checks that the promised function actually appeared — turning a silent no-op into a named
error at the one place that can still say which file was wrong.

The shipped verb list is read from the filesystem on every call rather than held in a constant, so
adding a verb file is the whole act of adding a verb, and help can never advertise something the
build does not carry.

## Two layouts

In a checkout, `lib/` and `libexec/` sit beside `bin/`. In an install they are namespaced under the
program name — `lib/plan-xp/`, `libexec/plan-xp/commands/` — because a shared prefix such as
`/usr/local` holds every package's files in one `lib/`, and an unnamespaced `core.sh` would collide
with the next project's.

The entry point probes for the namespaced directory and falls back to the flat one. The installer
test exercises the installed shape specifically, so the resolution is proved rather than assumed to
work because it happens to work in place.

## What this build ships, and what it does not

Three verbs: `help`, `version`, and `init`.

`init` is the one verb that writes into a project plan-xp did not previously touch, and it carries
the narrowest write rule in the program: a path is written when it does not exist, and is otherwise
reported and left alone. It supplies no path it was not given — the root is `--root` or the working
directory, never discovered — and the zone it emits is validated by the `check-plan` shipped beside
it rather than trusted. The full rule is
[ADR-0020](../decisions/ADR-0020-the-scaffold-writes-only-what-it-creates.md).

`plan help` names the unimplemented verbs under their own heading rather than staying silent about
them. A reader who has seen the plan record will look for `plan board`, and silence reads as a
broken install rather than as unbuilt work.

Record validation ships as a second program, `check-plan`, and `bin/` carries both files. That is
the state until the repair capability becomes a verb; at that point the reduction to one file
happens, and not before, because shipping it earlier would leave the documented repair unreachable
in between.

Wrapping the existing linter as `plan validate` today would be the cheapest possible thing and is
deliberately not done. The verb frame is a story with its own acceptance, and a wrapper written
ahead of it would be a frame designed by whatever the first wrapper needed.

## Exit codes are interface

```text
0  the command did what was asked
1  a check the command performs did not hold
2  the invocation itself was wrong
```

Both programs use the same three, so a caller can branch on the difference between a failed check
and a bad invocation without parsing output. A usage error reporting as a failed check would make a
script retry something that will never succeed.

stdout carries data and stderr carries terminal UX. `plan version` prints one bare string and
nothing else, so a caller can capture it without stripping a banner.

## Unresolved

- `--rank-slots` has no obvious home in the verb vocabulary. It is a reporting mode of a validation
  program, and the verb it becomes is not decided.
- The completion script parses `plan help` output to discover verbs, which couples a user-facing
  format to a machine consumer. A machine-readable verb list is the right fix and does not exist.
- Nothing in the frame yet handles a global `--json` or `--plain`, and adding them after several
  verbs exist is harder than adding them before.
