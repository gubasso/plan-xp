# 054 — The Gate Survives a Hook That Never Fires

## Goal

A commit path that fires no pre-commit hook still meets this project's record gates before anything
leaves the machine, and the rule that makes that true is stated where a contributor reads it.

## Example

```console
$ git commit --no-verify -m "docs(plan): capture an idea"
[develop 4a1c8e2] docs(plan): capture an idea

$ git push
this project's plan zone passes this project's linter................Failed
```

Today the first command is the whole story, and a record that fails its own linter reaches a remote.

## Core

A gate that can silently not run is a gate asserted in prose. The commit hook is bypassed by a flag,
by a client that does not install hooks, by a tool that does not run them, and by an installation
that went wrong — and every one of those looks exactly like passing.

The record gates are cheap, so they run twice on the ordinary path and at least once on every path.
The expensive gates stay where they are, because a push that takes minutes is a gate people learn to
route around.

## In scope

- The record gates registered at push as well as at commit: this project's own zone, the worked
  example, the lane files, and the pending fragments.
- A rule in the contributor document that an implementation ends with the hooks run over all files.
- The same instruction in the adoption guide, for a project that copies the hook fragment.
- A case file asserting the wiring, because the meta hook proves a hook selects a file and proves
  nothing about which stage it runs at.
- The gate list in that case derived from the configuration rather than enumerated, so a gate added
  later cannot be forgotten.

## Out of scope

- Moving the expensive gates. The suite, the link check, and the formatter stay where they are.
- Removing any gate from the commit stage. This story adds a stage; it takes none away.
- Any statement about which version control a contributor uses. The hazard is general and the
  mitigation is too.
- A server-side check. This project does not own a receiving server.

## Governed by

- `AGENTS.md` — the rule that a shipped artifact is proven by a gate, and the dogfooding case that
  makes this project's own record subject to it.
- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — the reasoning that a commit
  hook cannot be enforced, already accepted here for a different purpose.
- `docs/explanation/validation.md` — which gate answers which question, and what each costs.
- `docs/reference/review-checklist.md` — what a reviewer confirms before a planning change merges.
- `docs/guides/adopting-plan-xp.md` — the hook fragment an adopting project copies.

## Amends

- `.pre-commit-config.yaml` — the record gates gain the push stage.
- `AGENTS.md` — the rule that an implementation ends at a gate run over all files.
- `docs/guides/adopting-plan-xp.md` — the same instruction for an adopting project.
- `share/init/pre-commit-plan-hooks.yaml` — the payload's fragment gains the push stage.
- `docs/explanation/validation.md` — which gates run at which stage, and why.

## Acceptance

- Every record gate is registered at the push stage as well as at commit —
  `gates::record_gates_run_at_push`.
- The covered set is derived from the configuration, so a new record gate cannot be missed —
  `gates::every_record_hook_is_covered`.
- All three stages are still installed by default — `gates::all_stages_are_installed`.
- The rule is stated in the contributor document and in the adoption guide —
  `gates::the_rule_is_stated`.
- The payload's hook fragment carries the same stage — `method::the_payload_gates_at_push`.

## Tasks

- [ ] Add the push stage to the four record gates.
- [ ] Add the same stage to the payload's hook fragment.
- [ ] Write the rule into the contributor document and the adoption guide.
- [ ] Add the case file, deriving the gate list from the configuration.

## Rabbit holes

- Moving the suite to push because the record gates moved — escape: a slow push is a gate people
  route around, and the suite already runs at commit.
- Enumerating the record gates in the case — escape: derive them, or the next gate added is the one
  that is not covered.
- Naming a version control as the reason — escape: the hazard is any path that skips a hook, and the
  rule reads better without an example.

## Done when

Every record gate runs at push as well as at commit, the payload's fragment does the same, a
contributor reads the rule where they read the others, and the wiring is asserted by a case rather
than by a comment.

## Revisions

None.
