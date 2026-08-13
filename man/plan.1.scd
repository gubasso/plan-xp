plan(1)

# NAME

plan - work with a project's plan zone

# SYNOPSIS

*plan* [--help] [--version] <command> [<args>]++
*plan init* [--root <dir>] [--plan-dir <path>] [--iteration-start <date>]++
	[--markdownlint] [--print-hooks] [--dry-run]++
*check-plan* [--rank-fix|--rank-slots] <plan-dir>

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

*help*
	Print usage, the commands this build ships, and the commands it does not.

*init*
	Scaffold a plan zone. Writes _.plan-xp.yml_ at the project root and the
	zone's documents, five lane files, and empty _stories/_ directory. It is
	create-only: a path that exists is reported and left alone, every
	destination is checked before the first byte, and a second run over a
	complete zone writes nothing and exits 0. It never creates _epics/_, never
	writes a first story, and never writes to a file it did not create. The
	emitted zone is validated by the *check-plan* shipped beside it; when that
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

*version*
	Print the version string on stdout and nothing else.

# THE CHECK-PLAN PROGRAM

Record validation ships as a separate program, *check-plan*, until the verb frame
that will absorb it lands. It validates every fact that spans more than one file:
ids unique across stories and epics, filename agreement in both directions, epic
document existence, dependency existence and cycles, work-lane gates, terminal
fields, open-question edges, outbound reference paths, type-conditional example
fences, and the two legal ranking rules.

*check-plan* <plan-dir>
	Validate without writing. Exits 0 when the record is coherent, 1 when a
	check does not hold, and 2 when the invocation is wrong.

*check-plan --rank-slots* <plan-dir>
	Report the legal candidates for each position in _backlog.yml_ and
	_todo.yml_ without writing.

*check-plan --rank-fix* <plan-dir>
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
plan directory given. An outbound reference in an *Amends* section resolves
against that root. The file is required: with none above the zone there is no
root to resolve against, and the linter says so rather than guessing.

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
