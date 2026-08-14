# 055 — The Method Teaches an Optional Companion

## Goal

A project running many parallel sessions learns how a second version control on top of git helps, and
learns its hazard first — while the program itself never gains an opinion about which version control
is underneath.

## Example

```console
$ jj --ignore-working-copy log
@  znkkpsqq  (empty)
│ ○ mzvwutvl  graph@ feat: eligibility from the record
│ ○ kxryzmsm  lint@  fix: rank check across lanes
├─╯
○  zzzzzzzz  develop
```

Today a project running three sessions has three checkouts and no single place that says what each
one is doing.

## Core

The program speaks git and the operator speaks whatever they like. No verb, no hook, and no recipe in
this repository may execute the companion, because a probe is how an optional tool becomes an
expected one, and the single assumption this method makes is a documentation directory.

The hazard is stated before the benefit. The companion runs no git hooks, so a gate that looked like
it was running stops — and a guide that led with the benefit would be advertising.

## In scope

- The boundary decision, and the rule it carries: the program never invokes the operator's version
  control.
- The method document gains a short optional-companion section, naming it optional in the sentence
  that first names it.
- A guide carrying the substance: colocation, so git tooling and the hooks are unaffected; the hazard
  and the push-stage mitigation; the session rules — a read-only query that does not snapshot the
  working copy, a capture that names its paths rather than sweeping everything, reading the operation
  log before undoing anything, and one workspace per long-running session with the stale-copy repair.
- Why it helps, as capability rather than advocacy: every session's working copy visible in one place,
  workspaces that are not tied to a branch, one operation log across all of them, and a conflicting
  rebase that succeeds with the conflict recorded so integration stops depending on order.
- The known limits, listed because a guide that omits them is a sales page.

## Out of scope

- Any dependency, probe, or fallback in the program. The companion is not an optional runtime
  dependency, because that rule governs a tool that improves output and this one would change what
  the program does.
- Naming the companion in the page that owns the single-assumption rule. Naming a tool inside that
  page is how an assumption starts.
- Requiring it anywhere, or gating on it.
- Teaching a branching model. The guide teaches the tool's own concepts and stops.

## Governed by

- `docs/decisions/ADR-0012-a-program-may-declare-optional-runtime-dependencies.md` — the rule this
  companion deliberately does not fit, and the reason it does not.
- `docs/explanation/host-integration.md` — the single assumption, which is the whole argument against
  a requirement.
- `docs/decisions/ADR-0016-the-repository-is-self-contained.md` — the citation-not-prerequisite rule
  the guide's outbound links obey.
- `docs/plan/stories/054-the-gate-survives-a-hook-that-never-fires.md` — the mitigation the guide
  relies on, which has to exist before anything tells a reader to rely on it.
- `docs/decisions/ADR-0021-the-method-travels-with-the-zone.md` — why the payload's mention has to
  stand alone.
- `docs/guides/adopting-plan-xp.md` — the house style the guide follows.

## Amends

- `docs/decisions/ADR-0037-the-program-speaks-git.md` — new: the boundary and the rule it carries.
- `docs/guides/using-jujutsu.md` — new: colocation, the hazard, the session rules, and the limits.
- `share/init/AGENTS.md` — the optional-companion section.
- `docs/AGENTS.md` — the rule-ownership row.

## Acceptance

- The decision carries one status, stays inside the budget, and names at least two options —
  `decisions::one_status`, `decisions::within_budget`, `decisions::alternatives_recorded`.
- No shipped executable, hook, or recipe invokes the companion —
  `gates::the_program_never_invokes_jj`.
- The payload names it as optional in the same sentence it first names it —
  `method::the_companion_is_marked_optional`.
- The payload states the hazard and the mitigation — `method::the_companion_states_its_hazard`.
- The payload survives its own gates — `method::no_placeholder_survives`,
  `method::links_are_absolute_or_absent`, `method::teaches_no_filesystem_index`,
  `method::zone_still_validates`.
- Every link in the guide resolves — the `lychee-system` hook at `pre-push`.

## Tasks

- [ ] Write the boundary decision, rejecting the optional-dependency framing explicitly.
- [ ] Write the guide, hazard first.
- [ ] Add the payload's optional-companion section and the digest row.
- [ ] Add the case that runs the suite with the companion made unrunnable.

## Rabbit holes

- Adding a probe to the environment report so a reader knows whether it is installed — escape: that is
  precisely how optional becomes expected, and the decision forbids it.
- Recommending it, rather than describing what it does — escape: capability, not advocacy; the limits
  section is the test.
- Omitting the missing-hooks limit because the mitigation exists — escape: the mitigation is the
  reason the limit is survivable, and both go in.

## Done when

A decision records the boundary, a guide teaches the companion hazard first and limits last, the
payload names it as optional, and the full suite passes with the companion made unrunnable — proving
nothing this project ships depends on it.

## Revisions

None.
