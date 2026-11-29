---
skill: true
description: "Use when you receive corrective feedback — a PR/code review comment, or the user directly saying to do something differently — to check whether it generalizes into a new or updated convention doc."
---

# Capturing feedback as conventions

**Rule:** When corrected — a GitHub review comment, a user telling you mid-task
to do something differently, a repeated nudge — don't just apply the fix and
move on. Ask whether the correction generalizes beyond this one instance. If it
does, classify it with the layer-classification steps in
[`docs/conventions/README.md`](../README.md) and add or update a convention doc
(or, if tooling can enforce it, a lint/formatter rule) so the next task gets the
guidance without repeating the mistake.

**Why:** Feedback that lives only in a conversation or a PR thread is
invisible to the next session and the next agent — the same correction recurs,
costing another review cycle. A correction is also the highest-signal source of
a new convention: it is an empirically verified mistake, not a speculative rule
someone guessed might matter.

**Watch out:** Not every correction generalizes. Strip the incident away and
ask: would this rule still be worth writing in a codebase where the mistake had
never happened? If not, it is a tripwire, not a convention: apply the fix, add a
test or lint rule if the mistake could recur, and capture no prose. If it does
generalize, write the Why as the reason the practice is better code, not as the
story of the mistake, and extend an existing doc rather than adding a
near-duplicate. If a linter or formatter could catch it mechanically, route it
to tooling instead of prose: conventions move one way, from docs into tooling.
Land the convention or tool in the same change as the fix. Full workflow:
[`docs/managing-conventions.md`](../../managing-conventions.md#capturing-a-learning).

## Verify

- Feedback that reflects a generalizable rule has a corresponding convention
  doc (new or updated), correctly classified per the layer table.
- Feedback that only guards one past mistake (a tripwire) is applied to the
  immediate change, backed by a test or lint rule where it could recur, without
  spawning a convention doc.
- A new or updated doc's Why states why the practice is better code, not the
  incident that prompted it.
- Feedback a linter/formatter could enforce is routed to tooling config, not
  captured as prose.
