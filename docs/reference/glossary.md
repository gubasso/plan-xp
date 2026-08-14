# Glossary

Each term points to the page that owns its rules.

- `badge` — a presentation marker derived from the record, such as dependency-blocked or
  question-blocked. Rules: [The plan record](../explanation/plan-record.md).
- `canonical YAML subset` — the flat, one-level, flow-sequence form the linter accepts. Rules:
  [Lane entry](./lane-entry.md).
- `chore` — necessary work without a customer-visible outcome. Rules:
  [Stories and estimation](../explanation/stories-and-estimation.md).
- `cycle time` — elapsed time from the first entry into `doing` until close, derived from repository
  history. Rules: [The plan record](../explanation/plan-record.md).
- `eligible` — every needed id is closed and no open question blocks the entry. Rules:
  [The plan record](../explanation/plan-record.md).
- `epic` — the entry field naming one end state document under `epics/` by id, and that document.
  Single-valued, never a sequencing fact, and never a stored completion state. Rules:
  [The plan record](../explanation/plan-record.md).
- `host` — the project a plan zone belongs to. Rules:
  [Host integration](../explanation/host-integration.md).
- `lane` — one YAML file whose membership supplies workflow state. Rules:
  [The plan record](../explanation/plan-record.md).
- `legal ranking` — an order satisfying the eligibility partition and the dependency extension rule.
  Rules: [The plan record](../explanation/plan-record.md).
- `needs` — the entry field naming ids that must close before work may proceed. Rules:
  [Lane entry](./lane-entry.md).
- `plan config` — the schema-validated `.plan-xp.yml` at the project root, holding what a tool reads
  and the record cannot supply. Rules: [Config](./config.md).
- `plan zone` — the directory holding the record, declared by `plan_dir` relative to the project
  root. Rules: [Plan zone layout](./plan-zone-layout.md).
- `points` — `1 | 2 | 3` units of irreducible human judgment. Rules:
  [Lane entry](./lane-entry.md).
- `project root` — the directory an outbound reference resolves against, being the directory that
  holds `.plan-xp.yml`. Rules: [Host integration](../explanation/host-integration.md).
- `review dwell` — time between entry into and exit from `review`, derived from the journal. Rules:
  [The plan record](../explanation/plan-record.md).
- `rework rounds` — entries into `doing` beyond the first, derived from the journal. Rules:
  [The plan record](../explanation/plan-record.md).
- `spike` — time-boxed research whose output is an answer rather than behaviour. Rules:
  [Stories and estimation](../explanation/stories-and-estimation.md).
- `story` — one vertical, demonstrable unit of planned change. Rules:
  [Stories and estimation](../explanation/stories-and-estimation.md).
- `task` — an implementation step inside a story, not a separate plan record. Rules:
  [Story and epic headings](./story-headings.md).
- `transition event` — one lane change, stated by the record as an instant, the lane left, and the
  lane entered. Rules: [Transition journal](./transition-journal.md).
- `transition journal` — one append-only stream per entry, holding that entry's transition events.
  Rules: [Transition journal](../explanation/transition-journal.md).
- `velocity` — points from done entries per configured iteration, derived rather than stored. Rules:
  [Stories and estimation](../explanation/stories-and-estimation.md).
- `warning` — a diagnostic the writer can repair, reported without affecting an exit code. Rules:
  [Diagnostics](./diagnostics.md).
