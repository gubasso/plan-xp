plan(1)

# NAME

plan - work with a project's plan zone

# SYNOPSIS

*plan* [--help] [--version] <command> [<args>]++
*plan next* [<plan-dir>]++
*plan validate* [<plan-dir>]++
*plan init* [--root <dir>] [--plan-dir <path>] [--iteration-start <date>]++
	[--markdownlint] [--print-hooks] [--dry-run]++
*plan epic* [--json] [--write] [<epic-id>] [<plan-dir>]++
*plan epics* [--json] [<plan-dir>]++
*plan fix* [--slots] [<plan-dir>]

# DESCRIPTION

*plan-xp* is a planning method and the tooling that validates it. The method is a
plan zone: a directory inside a project's own documentation directory holding a
charter, five lane files, one document per story, one per epic, and a list of
open questions. The record is plain YAML and markdown, so it is readable,
greppable, and diffable before any tool exists.

This manual page documents the commands this build ships. Commands named in the
project's plan record but not yet implemented are listed by *plan help* under
their own heading and are not available.

# COMMANDS

A verb that reads the record takes the plan directory as an optional argument.
With none, the zone is discovered by walking up from the working directory to
the first _.plan-xp.yml_ and joining its _plan_dir_, so the verb runs from
anywhere inside a project. With one, the walk starts at that directory instead,
which is how another project's zone is reached. A walk that finds no config is a
usage error and exits 2: nothing was named and nothing was found, so there is no
record to judge.

*help*
	Print usage, the commands this build ships, and the commands it does not.

*init*
	Scaffold a plan zone. Writes _.plan-xp.yml_ at the project root and the
	zone's documents, five lane files, and empty _stories/_ directory. It is
	create-only: a path that exists is reported and left alone, every
	destination is checked before the first byte, and a second run over a
	complete zone writes nothing and exits 0. It never creates _epics/_, never
	writes a first story, and never writes to a file it did not create. The
	emitted zone is validated by the checks shipped beside it; when those
	program is absent the check is reported as skipped rather than passing
	silently.

	*--root* <dir>
		The project root. Defaults to the working directory and is
		never discovered, so the command cannot write into a parent
		project by surprise.

	*--plan-dir* <path>
		The zone, relative to the root. There is no default. When it is
		absent and stdin is a terminal the command asks; when stdin is
		not a terminal the invocation is wrong and exits 2.

	*--iteration-start* <date>
		The iteration anchor. Defaults to the day the command runs,
		which is the only non-deterministic thing it does.

	*--markdownlint*
		Write the two heading-shape configs, refuse when a discovered
		markdownlint config already sets MD043, and print the hook
		entries that make the configs into gates. All three or none.

	*--print-hooks*
		Print the pre-commit fragment on stdout with the zone
		substituted, writing nothing.

	*--dry-run*
		Report every line it would write, and write nothing.

*next*
	Print what to start: the topmost entry of _doing.yml_, or of _todo.yml_
	when that lane is empty, as one line of id, title, points, and story
	path on stdout. The title is the story document's own H1, because the
	record deliberately holds none. Two empty lanes print nothing and exit 0.
	It is a head read rather than a search: R1 makes the topmost entry of
	_todo.yml_ eligible by construction, and scanning for the first eligible
	entry would hide a record that violates the rule.

*validate*
	Report whether the record is coherent. Runs the cross-file checks
	shipped beside this command, and adds the schema checks when *check-jsonschema*
	is on PATH. On success it prints a census of the record and a line
	naming whether the schema half ran; when the checker is absent that line
	says so rather than passing silently. Exits 1 when either half rejects
	the record.

*epic* [<epic-id>] [<plan-dir>]
	Resolve one epic into its execution plan: a header of points closed
	over points total and the count still open, then the entries grouped
	into _eligible now_ and _blocked_, each naming its type, points, lane,
	and story document path. Membership is searched from the entries and the
	order is the graph's under a filter, so the epic contributes selection
	and nothing else. Prerequisites serving another epic or none are
	included and marked, because a plan that hides an entry the work waits
	on cannot be executed. With no id, lists the epic ids. An unknown id
	exits 2.

	*--json* emits the same answer against
	_share/schema/plan-epic.schema.json_, which ships beside the program.
	*--write* writes that payload under _$XDG_CACHE_HOME/plan-xp/_ and
	prints its path. The file is a cache and never authoritative: it is
	rewritten on every call, read back by no verb, required by no check,
	and outside the project.

*epics* [<plan-dir>]
	One row per document under _epics/_: the id, the slug, a bar of points
	closed over points total, and the count of entries not yet closed.
	Membership is searched from the entries, which is the one direction it
	runs — the document holds no member list. An epic no entry has joined
	renders at zero rather than being omitted, and an empty _epics/_ exits 0
	with no output. It reports no epic as stale.

	*--json* emits the same rollup as an object, each entry carrying the id,
	the slug, the two point counts, what is open, and whether the epic is
	closed out — derived, and not the same claim as done.

*move* <id> --to <lane> [flags] [<plan-dir>]
	Perform a lane transition: relocate the entry's block, append the event
	to _journal/<id>.tsv_, and repair the ranking. Every check runs before
	the first byte is written, so the command performs the whole transition
	or writes nothing and names the check that stopped it.

	The block is relocated line for line and no YAML is re-serialised, so a
	comment, a _note_, and a blank line survive the move.

	*--to closed* requires *--outcome* (_done_, _cut_, or _reshaped_);
	_reshaped_ additionally requires *--succeeded-by*. *--closed* defaults to
	today in UTC so the field and the event cannot disagree. *--dry-run*
	prints the same report and writes nothing.

	Moving into _doing_ or _review_ requires every id in _needs_ closed and
	no open question naming the entry; failing that is exit 1. Naming the
	lane the entry already occupies is exit 2.

	When _.plan-xp.yml_ carries a *commit* block, the transition is also
	committed, from one of two fixed shapes:

	```
	<type>(<scope>): move <id> <slug> from <from> to <to>
	<type>(<scope>): close <id> <slug> as <outcome>
	```

	The commit names the paths the move wrote and nothing else, and the
	project's own hooks run. *--no-commit* writes the record and leaves the
	commit to the caller. Without the block, nothing is committed.

*version*
	Print the version string on stdout and nothing else.

# THE CROSS-FILE CHECKS

*plan validate* and *plan fix* run one implementation of the checks, so the gate
a hook calls and the gate a person calls cannot disagree. It ships under
_libexec_ and is on no PATH. It validates every fact that spans more than one
file:
ids unique across stories and epics, filename agreement in both directions, epic
document existence, dependency existence and cycles, work-lane gates, terminal
fields, open-question edges, outbound reference paths, type-conditional example
fences, and the two legal ranking rules.

*plan validate* [<plan-dir>]
	Validate without writing. Exits 0 when the record is coherent, 1 when a
	check does not hold, and 2 when the invocation is wrong.

*plan fix --slots* <plan-dir>
	Report the legal candidates for each position in _backlog.yml_ and
	_todo.yml_ without writing.

*plan fix* <plan-dir>
	The only write mode. Performs a stable eligibility partition and stable
	topological repair in _backlog.yml_ and _todo.yml_, and a stable sort by
	close date in _closed.yml_. It moves original line blocks without
	re-serialising YAML, so it is deterministic, byte-identical on legal
	input, idempotent, and non-canonical. Never invoke it from a hook:
	validation must remain falsifiable.

The plan directory argument is required and has no default. A built-in default
would be this program asserting a directory layout it has no business asserting.

# THE CONFIG FILE

_.plan-xp.yml_ at the project root carries what a tool needs and the record
cannot supply. Every key is required and none has a default.

*plan_dir*
	Path from the project root to the plan zone.

*iteration*
	A mapping with _start_ and _length_days_, the window velocity is summed
	over.

The project root is the directory holding the file, found by walking up from the
directory a command was given, or from the working directory when it was given
none. An outbound reference in an *Amends* section resolves against that root.
The file is required: with none above the zone there is no root to resolve
against, and the tooling says so rather than guessing.

# HOST INTEGRATION

plan-xp requires that a project has a documentation directory. It asserts nothing
about how that directory is organised. A story's *Governed by* section names the
sources a work session must load and its *Amends* section names the documents the
work must leave changed; whether those are decision records, reference pages,
specifications, or plain notes is the host project's choice. The only gate is
that a named path resolves.

# EXIT STATUS

*0*
	The command did what was asked.

*1*
	A check the command performs did not hold.

*2*
	The invocation itself was wrong.

# FILES

_.plan-xp.yml_
	The project config, at the project root.

_<plan_dir>/_
	The plan zone: _charter.md_, _open-questions.md_, _lanes/_,
	_stories/_, and _epics/_.

_$PREFIX/share/plan-xp/example/_
	A worked project a reader can run the linter against.

_$PREFIX/share/plan-xp/init/_
	The files a scaffold emits into a new project.

_$PREFIX/share/plan-xp/schema/_
	The lane and config JSON Schemas, for a project's own hook runner.

# SEE ALSO

*check-jsonschema*(1), *pre-commit*(1)

https://github.com/gubasso/plan-xp

# LICENSE

Dual-licensed under MIT or Apache-2.0, at your option.
