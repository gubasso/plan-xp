# AGENTS

Single source of truth for how `plan-xp` works. `README.md` orients a reader; this file holds the
rules. Keep it a digest — rules and pointers, never a rule dump.

## What the product is

plan-xp is two deliverables that ship together and are judged as one: a planning method, and the
tooling that proves a project's record obeys it. The method without the tooling is advice; the
tooling without the method is a linter for a format nobody explained. Neither may be changed alone.

- `bin/`, `lib/`, `libexec/` — the program.
- `share/schema/` — the two JSON Schemas a consumer validates against.
- `share/init/` — the payload a scaffold copies into another project. It is someone else's file the
  moment it lands, which is why `dprint.json` excludes it from formatting.
- `share/example/` — a worked project the linter runs against.
- `docs/` — the documentation, organised by reader need. See `docs/AGENTS.md`.
- `test/` — the bats suite.

`docs/` is a code project's docs root, not a knowledge base's `_docs/`. There is no `_docs/` here and
there must not be one.

## Non-negotiable: the host stays unassumed

plan-xp requires that a host project has a documentation directory. That is the entire assumption.

It asserts nothing about how that directory is organised, whether the project keeps decision records,
or what kind of document an outbound reference names. The two config keys have no defaults for this
reason, and no default may be added to either the schema or the program. Anything that resolves is
valid; whether it was the right document is a review responsibility, stated as such.

`docs/explanation/host-integration.md` owns the full rule.

## Non-negotiable: the repository is self-contained

Everything needed to understand, build, operate, or gate plan-xp is in this repository. An outbound
reference is a public link offered as further reading, never a prerequisite — and never a dependency
on a personal, local, or mutating path, repository, or tool.

Knowledge a change leans on comes in with the change, as a doc, an ADR, or a comment; the link stays
as a citation and the borrowed substance stays here.

The test: clone this repository alone onto a machine that has nothing else of ours. If a reader, a
build, or a gate still needs something outside it, that something belongs in.

## Non-negotiable: a shipped artifact is proven by a gate

Every executable, schema, payload, and record this project ships carries three obligations in the
same change: a hook in `.pre-commit-config.yaml`, a case under `just test`, and every tool it needs in
the `flake.nix` devShell. An artifact asserted in prose and not gated reads as verified and is not.

The dogfooding case is part of this: this project's own `docs/plan/` must pass this project's own
linter, and that is a hook.

## Non-negotiable: no document narrates its own history

A file states what is true now. It never narrates how it got that way — no `formerly`, no
`used to`, no `this replaces`, no `inherited from`, no patch-series markers on the code a change
touched, and no note explaining why something is absent. A reader arriving today has no idea what
yesterday looked like, and telling them costs a sentence they cannot act on.

The test: delete the clause. If nothing a reader can act on disappeared, it was archaeology.

Two homes are exempt, because holding history is their entire job. A decision record says why one
option was chosen over others at the time, and is frozen once accepted. A story's `Revisions` section
records changes to the agreement made after that story's own work began — not where the story came
from. Git history holds the rest, and holds it better.

This binds every change, including the one that removes something: a deletion leaves no trace in
prose, only in the log.

## Non-negotiable: no document indexes the filesystem

A list, a table, or a tree earns its place by what its entries teach — what a directory reserves,
what a file specifies, its domain and scope. Strip the paths out and read what is left: if nothing
teaches, it was a listing of the tree and the filesystem already owns that.

## Decisions

Record every significant, hard-to-reverse decision as an ADR under `docs/decisions/`, one decision
per file, at or below 350 words, with exactly one `Status`.

Valid statuses: `Ideation`, `Proposed`, `Accepted`, `Implemented`, `Deprecated`, `Superseded`,
`Rejected`.

An accepted decision is never deleted and never left to mislead. A replaced decision gets a new
superseding record; a decision whose context evaporated is marked `Deprecated`; a decision changed
only in part keeps its status and gains an `Amended by ADR-NNNN` line under `Status`. A record's body
is frozen once accepted and is never rewritten to describe the present — that is what the subsystem
pages in `docs/explanation/` are for.

## Authoring

- Keep each fact in one source of truth and cross-link instead of duplicating.
- Reference must be true of what exists. A capability that is only a story belongs in `docs/plan/`.
- A subsystem page exists only for a subsystem that exists, and ends with an `Unresolved` list.
- No bold and no italics. Identifiers and paths in inline code. Every fenced block declares a
  language, with `text` when none applies.
- Shell: `set -euo pipefail` plus `shopt -s inherit_errexit`, an explicit `main`, namespaced
  functions, one public function per file, `printf` over `echo`, stdout for data and stderr for
  everything else, and `trap ... EXIT INT TERM` for any temp state.
- Shell formatting is `shfmt -i 2 -ci -bn -s`, and every file is shellcheck-clean.

## The plan record

This project plans with its own method. `docs/plan/` is the record, and the topmost entry of
`lanes/doing.yml` — or of `lanes/todo.yml` when that lane is empty — is the current story.

A capability named in `docs/plan/` is not a capability this build has. `plan help` is the authority
on what ships.
