# Open questions

## Q-001 — Does `plan` share the linter's parser, or shell out to it?

Raised: 2026-08-12 while specifying the verb frame. `bin/check-plan` already holds a canonical-YAML
reader, an edge-set builder, an eligibility predicate, a lane-ordering helper, and now a config
reader, and it is the one artifact whose correctness the suite currently proves.
Blocks: 004 — the first verb fixes the answer for every verb after it.
Exit: spike 003, measuring how much of the linter would actually move into a sourced library.

## Q-002 — How does `plan flow` report on a shallow clone?

Raised: 2026-08-12. A view may report unknown; what is undecided is whether unknown is per measure or
for the whole verb, and whether a shallow clone is detected or inferred from absent history.
Blocks: 013, 014 — the three measures degrade differently, and the aging chart degrades differently
again: a truncated history yields bars that look short rather than absent.
Exit: a measurement against a real shallow checkout of this repository.
