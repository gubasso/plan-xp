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
lib/core.sh                     global flags, dispatch, and where the zone is
lib/record.sh                   the one reader of a record: config, root walk, lane scan
libexec/commands/cmd_<verb>.sh  one public function, plan::cmd::<verb>
```

The entry point holds no business logic. It resolves its own path through symlinks, decides between
the checkout layout and the installed layout, sources the eager libraries, and calls `plan::main`.
That is all it will ever do, so it does not grow when the program does.

`record.sh` is the reason a verb and the linter cannot disagree about what a lane file says. Both
read the record through it, and its scan reports through a sink the caller supplies: a gate reads a
malformed entry as a failure, a view reads the same entry as a note and prints the answer it already
had. `check-plan` binds the same library, which is why it carries a copy of the entry point's layout
resolution — the bind is the one step that cannot itself be shared.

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

## Where the plan directory comes from

A verb that reads the record takes the zone as an optional argument. With none, the frame walks up
from the working directory to the first `.plan-xp.yml` and joins its `plan_dir`; with one, the walk
starts at that directory instead. One mechanism serves both, so a foreign zone is reached by naming
it and the everyday call is the verb alone. The decision is
[ADR-0019](../decisions/ADR-0019-the-plan-directory-is-discovered.md).

The resolution lives in the frame and is called by the verbs that take a zone, never reimplemented
inside one. `init` is not among them: it writes, and discovering a root there would let a scaffold
land in a parent project by surprise, so its root is `--root` or the working directory.

Finding no config is a usage error at exit 2, distinct from a record that fails a check at exit 1.
Nothing was named and nothing was found, so there is no record to judge, and the diagnostic names the
directory the walk started from — the one fact that explains the result.

## What this build ships, and what it does not

Five verbs: `help`, `version`, `init`, `next`, and `validate`.

`next` answers what to start, in one line of fields on stdout, and there is no flag for a machine
format because the one format is already parseable. It is a head read: R1 makes the topmost entry of
`todo.yml` eligible by construction, so searching down the lane would hide a record that violates the
rule ranking exists to keep. It never gates — a record it cannot fully read still has a head, and the
defects reach stderr as notes.

`validate` reports both halves of the split. It runs the linter, adds the schema checks when
`check-jsonschema` is on PATH, and names which of the two happened rather than reporting a check
nobody ran as a pass. It is the one verb that wants an exit code and nothing else from the linter,
which is why it invokes it rather than reimplementing what it does.

`init` is the one verb that writes into a project plan-xp did not previously touch, and it carries
the narrowest write rule in the program: a path is written when it does not exist, and is otherwise
reported and left alone. It supplies no path it was not given — the root is `--root` or the working
directory, never discovered — and the zone it emits is validated by the `check-plan` shipped beside
it rather than trusted. The full rule is
[ADR-0020](../decisions/ADR-0020-the-scaffold-writes-only-what-it-creates.md).

`plan help` names the unimplemented verbs under their own heading rather than staying silent about
them. A reader who has seen the plan record will look for `plan board`, and silence reads as a
broken install rather than as unbuilt work.

The rank repair ships as a second program, `check-plan`, and `bin/` carries both files. That is the
state until the repair becomes a verb; at that point the reduction to one file happens, and not
before, because shipping it earlier would leave the documented repair unreachable in between.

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

## A machine format is verb-local

There is no global `--json` and there will not be one. A verb offers a machine format only when its
answer has a shape worth fixing, and offering it obliges that verb to ship a schema under
`share/schema/` and a case that validates its output against it. A drawing has no such shape, and
`plan next` already prints one line of separated fields, so neither gains a flag.

The reasoning, and the global flag it rejects, is
[ADR-0027](../decisions/ADR-0027-a-machine-format-is-a-flag-on-the-verbs-that-have-structure.md). A
caller reads `--help` to learn whether a given verb has one.

## Unresolved

- `--rank-slots` has no obvious home in the verb vocabulary. It is a reporting mode of a validation
  program, and the verb it becomes is not decided.
- The completion script parses `plan help` output to discover verbs, which couples a user-facing
  format to a machine consumer. A machine-readable verb list is the right fix and does not exist.
- `--plain` has no stated policy. The colour rule decides when colour carries data, and whether a
  caller may switch it off by flag rather than by environment is not decided.
