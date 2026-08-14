# Open questions

A question earns a place here by blocking named work. One that blocks nothing belongs in a drafts
workspace, and the linter says so rather than letting it sit invisible.

## Q-003 — May a fragment's position name an id that only another fragment introduces?

Raised: 2026-08-14. Two sessions in sequence is the ordinary case: the second captures beneath the
thing the first just captured, so the target exists only as a fragment. Resolving it gives the drain
a two-phase order and doubles every drift class; refusing it makes an operator capture, drain, and
capture again on the common path.
Blocks: 051, 052 — the drain either resolves fragment-to-fragment positions within one pass or
refuses them, and the drift vocabulary differs either way.
Exit: a decision recorded against a worked two-session capture, with the refusal's cost measured
rather than assumed.

## Q-004 — Does a fragment landing in `todo` owe a transition event?

Raised: 2026-08-14. A capture is treated as a creation rather than a move, which is why a fragment
may claim only a planning lane. But the journal's completeness claim has to say what an entry that
predates the journal looks like, and a landed entry has the same shape as one.
Blocks: 052 — the journal's completeness claim and the drain's write set disagree until this is
settled.
Exit: agreement with whichever of the two rounds settles the journal's treatment of an entry it
never witnessed arriving.
