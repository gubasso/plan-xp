# Open questions

A question here blocks named entries until it is answered. A question that blocks
nothing belongs in a drafts workspace, and the linter rejects one that has no
`Blocks:` line.

`Blocks:` is a comma-separated id list before an optional em dash and its reason.

Start from `templates/question.md` in the plan-xp data directory. It is kept out
of this file on purpose: its placeholder ids name no entry, so a zone that shipped
with the question already in it would fail the linter on its first run.
