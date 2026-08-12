plan(1)

# NAME

plan - work with a project's plan zone

# SYNOPSIS

*plan* [--help] [--version] <command> [<args>]++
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

_<plan-dir>/config.yml_ carries what a tool needs and the record cannot supply.
Every key is required and none has a default.

*docs_root*
	Path from the project root to the project's documentation directory.

*plan_zone*
	Path from the documentation directory to the plan zone.

*iteration*
	A mapping with _start_ and _length_days_, the window velocity is summed
	over.

Together *docs_root* and *plan_zone* state how deep the zone sits, which is how
the project root is computed. An outbound reference in an *Amends* section
resolves against that root. Without the file the root is guessed two levels up
and the guess is announced as a warning.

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

_<docs_root>/<plan_zone>/_
	The plan zone: _charter.md_, _config.yml_, _open-questions.md_,
	_lanes/_, _stories/_, and _epics/_.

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
