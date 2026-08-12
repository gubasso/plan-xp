# Session storage

What the session store does today. Present tense, because a reference page
records state; the story that changed it records the diff.

## At rest

A stored session value is encrypted. Inspecting the state file yields no token
material.

## Recovery

A restarted process recovers an existing session without a caller reissuing it.
The stored format carries a version field, so the next change can migrate it.
