# Managing conventions

agent-apropos delivers conventions. This guide is about keeping them worth
delivering: getting them out of an existing codebase, capturing new ones as they
surface, writing them well, moving them into tooling once they are understood, and
pruning the ones that no longer pay for their context.

Each workflow below opens with the principles behind it and ends with a prompt
you can hand to your coding agent. The layer model and frontmatter they rely on
are defined in [`docs/conventions/README.md`](conventions/README.md).

## Principles

- **The most deterministic trigger wins.** File guidance under the cheapest
  mechanism that reliably fires it: tooling > path > content > intent >
  always-loaded. Guidance that fires at the wrong moment, or always, gets
  skimmed.
- **A convention teaches a practice, not a tripwire.** It says how good code is
  written here. Catching one specific past failure is a test's job, or a
  linter's. The deciding question: *would this rule still be worth writing in a
  codebase where the bug had never happened?*
- **Prose is an incubator.** A rule that is well understood graduates into a
  linter or generator and its prose is deleted. Movement is one way, from docs
  into tooling.
- **A rule earns its trigger by applying where it fires.** A rule injected into
  edits it has no bearing on trains agents to skim everything that is injected.
- **Prose about code drifts, and the code wins.** Verify every checkable claim
  before committing it. When a claim and the code disagree, correct or delete the
  claim in the same change, never as a follow-up.
- **Nothing is silently dropped.** Moving, merging and deleting guidance leaves
  a record of where each piece went and why.

## Bootstrapping from an existing codebase

Most repos are not starting from zero. Their conventions exist already, scattered
across a README, a wiki, ADRs, linter config, and people's heads. Restructuring
them is a one-time migration, and a migration done well has two properties:
nothing is lost, and nothing is kept just because it was there.

- **Keep a migration record.** A reference-only doc (no frontmatter) in
  `docs/conventions/` listing every source, where its content went, and every
  deletion with its reason: moved to tooling (name the checker), merged as a
  duplicate, dropped as stale or contradicting a sibling rule, or kept as
  reference. Reviewers can then check the migration instead of trusting it.
- **Leave a stub where each old guide was** pointing at its new home. Delete the
  stubs only once every rule they carried is confirmed to exist as a convention.
- **Don't migrate description.** Component overviews, folder tours and config
  tables are not rules. They stay with the code or in history.
- **Be precise about partial handovers.** When a checker covers only part of a
  rule, say so and keep the residual judgment as a (narrower) rule. "Moved to
  tooling" must mean the tool really enforces all of it.
- **Protect the root file's budget.** Leave a practice out of Layer 1 if it is
  not universal, even when it has no trigger elsewhere.

After `agent-apropos init`, hand your agent a prompt along these lines:

```
Read docs/conventions/README.md to learn agent-apropos's three-layer convention
model (root file, scoped rules, intent skills), then the "Classifying an
instruction" section of
https://github.com/NEXL-LTS/agent-apropos/blob/main/docs/conventions/README.md#classifying-an-instruction
and the "Writing a rule" section of
https://github.com/NEXL-LTS/agent-apropos/blob/main/docs/managing-conventions.md
Then survey this repo's existing documentation (README, wiki
exports, ADRs, code comments, linter config) plus any patterns you can infer from
the code itself.

For each distinct convention you find:
- Classify it into exactly one layer, in that order. If a linter or formatter
  can enforce it, say which rule, and write no prose for it.
- Only keep a practice: something worth writing even in a codebase where the
  incident behind it never happened. Leave out one-off tripwires and
  descriptions of how the code is laid out.
- Draft it as a new file under docs/conventions/ (or docs/conventions/workflows/
  for Layer 3 skills) with the right YAML frontmatter, stating what the rule is,
  why it is better code, and a verification criterion. Only add to AGENTS.md if
  the convention is truly universal.

Don't invent conventions that aren't actually followed here. Record every
source in docs/conventions/MIGRATION.md: where each piece went, and the reason
for each piece you dropped, merged or moved to tooling. Replace each old guide
with a stub pointing at its new home rather than deleting it. List every file you
created or changed so I can review it, then run
`agent-apropos generate && agent-apropos lint` and fix anything that's flagged.
```

## Capturing a learning

Guidance that lives only in a conversation or a PR thread is invisible to the
next session, so the same correction recurs. A correction is also the best
source of a new convention you will get: a mistake that really happened, not a
rule someone guessed might matter. Learnings arrive from review comments, a user
saying "do it differently", a debugging discovery, a repeated mistake, or "we
should always X".

- **Decide whether it belongs at all.** Strip the incident away. If a practice
  remains, capture it and write its Why as the reason the practice is better
  code, not as the story of what broke. If nothing transferable remains, write a
  test or a lint rule instead, and capture nothing.
- **Classify it** in this order: tooling, universal, path, content, intent, or
  not at all (see
  [Classifying an instruction](conventions/README.md#classifying-an-instruction)).
  If a checker exists but is off, see
  [Graduating](#graduating-conventions-into-tooling) rather than writing prose
  around it.
- **Extend before you add.** If a doc already covers the concern, extend it.
  Never create a near-duplicate.
- **Aim the trigger at the cases the rule is about.** A `paths`-only rule fires
  on every edit in that directory. Adding a `contents` regex narrows it to edits
  that touch the construct.
- **Fix and improve in the same change.** Before making a corrective fix (a bug,
  a review comment, a failed test), ask whether it reveals a rule to document
  or a tool to build that would prevent the whole class of problem. If so, ship
  that with the fix, not as a follow-up that never comes.

A Layer 3 skill so the agent does this unprompted, e.g.
`docs/conventions/workflows/capturing-a-learning.md`:

```
---
skill: true
description: "Use when you are corrected or learn something mid-task (review
  feedback, a user asking for a different approach, a bug you tracked down) to
  decide whether it should become a convention, a test, or a lint rule."
---

Before applying the fix, ask: would this rule still be worth writing in a
codebase where this mistake had never happened?
- No: apply the fix only. If the mistake could recur, add a test or lint rule.
- Yes: if a linter could enforce it, configure the linter and write no prose.
  Otherwise pick the narrowest trigger that fits (a path, a code construct, a
  task intent; the root file only if it applies to every task), extend an
  existing doc if one covers it, or add one. Write the Why as the reason the
  practice is better code, and aim paths/contents at the edits it bears on.
Land the convention or tool in the same change as the fix. Run
`agent-apropos generate && agent-apropos lint` before committing.
```

## When a request breaks a convention

When a user asks for something a documented convention forbids, neither
silently comply nor silently refuse. Either way the convention and actual
practice drift apart without anyone deciding they should. Treat the request as a
review of that convention:

1. Name the convention and the failure it prevents.
2. Confirm the user still wants to diverge.
3. Settle what the divergence means: the convention needs refining, it needs a
   stated exception, or it stands.
4. Record that outcome in the same session (see
   [Capturing a learning](#capturing-a-learning)).

This rule applies to every task, so it belongs in the root file:

```
- Treat a request that contradicts a convention as a review of it. Say which
  convention it breaks and what that convention protects, check the user still
  wants to go ahead, then decide together whether the rule should change, gain
  an explicit exception, or stay, and write that decision down before the
  session ends.
```

The same applies to generated scaffolds. When a generator's output looks wrong
for the file at hand, say so and take its documented exception or change the
generator. Quietly reshaping the output drops the convention the scaffold
encodes.

## Writing a rule

The hook injects the whole file at edit time, so every line spends the agent's
attention. When the rules matching one edit add up to more than 10,000
characters, each is cut to its first paragraph, so lead with the rule itself.
One concern per file, as short as that concern allows.

```markdown
---
paths: ["<glob>"]
contents: ['<regex>']
---

# <Imperative title stating the rule>

<One or two sentences: what to do. Pair every prohibition with its alternative.>

**Why:** <the reason the practice is better code: the idiom it keeps
consistent, the structure it preserves, what a reader can then rely on.>

## Verify

- <a concrete check that the rule was followed.>
```

`agent-apropos review` turns each non-empty line under `## Verify`, up to the
next line starting with `#`, into its own checklist item. Keep one check per
line, keep that section last, and keep anything that isn't a check out of it.

- **Write the Why as a practice, not an incident.** A template that asks for
  "the failure it prevents" produces tripwires. Mentioning a failure is fine
  where it sharpens the reason, but a rule whose Why needs the incident to make
  sense does not belong here.
- **State a practice another codebase could adopt.** A tour of particular
  classes documents the code rather than guiding it, and goes stale as soon as
  the code moves. Cite a local example to illustrate, never as the rule.
- **Show the shape in code.** For a rule about code shape, include a minimal
  labelled anti-pattern block (`❌ Avoid`), plus a `✅ Prefer` block when the fix is
  not just deleting the bad. Purely procedural rules can skip examples.
- **Use placeholder names in examples** (`Record`, `details`), not real domain
  symbols. A real name goes stale silently and implies the pattern belongs to
  that one class. Framework symbols, file paths and verbatim commands keep their
  real spelling.
- **Name the counter-examples.** Before writing "don't do X", search the
  codebase for X. If a valid use exists, state the exception ("except in Y, where
  X is intentional because Z") instead of a blanket rule.
- **Verify every checkable claim** (a value, a name, a behaviour) against the
  code or the pinned library source before committing.
- **Keep orientation docs directional.** A doc that orients readers says where
  answers live, what is deliberately absent, and why. It does not copy constants,
  field lists or route tables the code already holds. Name the file instead.
- **Don't number headings or items used as identifiers.** Inserting one forces
  renumbering everything after it and its cross-references. Keep numbers for
  procedures whose order is the meaning.

Several of these are worth wiring as Layer 2 rules on your own docs (e.g.
`paths: ["docs/conventions/**/*.md"]`), so they arrive whenever an agent writes
a convention.

## Graduating conventions into tooling

Prose is a convention's *starting* form. Once a rule is well understood, it
should graduate into something that enforces itself: a linter rule (existing or
custom), or, for rules about producing new files, a generator. The bar for
"could a tool enforce this" has to be strict, or anything can be argued into a
custom lint rule:

- **Decidable from one file.** A checker can decide it from a single file's
  syntax tree or text, without cross-file resolution, type inference beyond what
  the tool already does, or judgment about intent or naming.
- **A named host and a detection.** Name the concrete tool (an existing rule, a
  new custom rule, a CI script) *and* what it would match on. A rule that cannot
  name both is not automatable and stays prose.

Then act on where the checker stands:

- **Already enforced** (the rule exists and is on): the doc is redundant. Delete
  it and repair inbound links.
- **Available but off:** if the tree already passes it, or a small fix makes it
  pass, turn it on in this change and delete the doc.
- **Not yet enforced** (turning it on needs real work, or the checker has to be
  written): open an issue or spec for the checker, one per convention, whose
  scope includes deleting the doc. Mark the doc just above its `## Verify`
  heading (and above any `_Reviewed:` line), and **keep it firing** until the
  checker ships. Deleting it early leaves a window where nothing guards the
  practice:

  ```markdown
  **Superseded by:** <link to the issue or spec>. A deterministic check replaces
  this rule; delete this doc when it ships.
  ```

- **Partially enforced:** the checker takes what it can decide. The residual
  judgment stays as a narrower rule.

A marker is a claim, so check it rather than trust it. If the checker has
shipped, delete the doc. If the linked issue is gone or abandoned, clear the
marker and review the rule again from the start.

Periodically point an agent at the existing rules and ask it to propose
graduations:

```
Read every file in docs/conventions/ (including docs/conventions/workflows/).
For each convention, decide whether it's still a genuine judgment call or
whether it's ready to graduate out of prose. It is automatable only if a
checker could decide it from a single file's syntax tree or text (no
cross-file resolution, no judgment about intent), and only if you can name
both the host tool and what it would match on.

1. Does an existing linter/formatter rule already enforce it, turned on? Name
   it. The doc is redundant: recommend deleting it.
2. Is there an existing rule that is available but off? Say whether the tree
   already passes it. If so, recommend turning it on and deleting the doc.
3. Otherwise, could a new or newly enabled lint rule enforce it? Name the host
   and sketch the detection. Recommend an issue for the checker and a
   "Superseded by" marker on the doc, which keeps firing until the checker
   ships.
4. Is it really about scaffolding new files/boilerplate rather than
   restricting existing code (e.g. "new operations must register in the
   dispatch table")? That's a generator candidate: describe what it would emit.
5. Can a checker take part of it? Say which part, and what judgment remains.
6. Otherwise, it genuinely requires judgment. Leave it as prose.

For any doc already marked "Superseded by", check the link: if the checker has
shipped, recommend deletion; if the link is dead, recommend clearing it.

Treat words like "always", "never", "must", and "must not" as a signal the
rule is a hard, mechanically-checkable constraint. Weigh those docs first.

Don't edit or delete anything yourself. List each convention with your
recommendation and reasoning so I can review before we implement the lint
rule or generator and retire the prose it replaces.
```

## Reviewing the corpus

Rules accumulate. The corpus is worth loading only while every rule in it still
earns the context it spends, so review Layer 2 rules periodically against four
gates, in order, stopping at the first that fires. Each rule gets exactly one
verdict and one action.

0. **Is it true?** Where a rule asserts how a language, library or external API
   behaves, check the claim against the pinned version's documentation or source.
   That the codebase already follows the rule proves nothing, since the rule is
   why it does; nor does the claim describing a checkable shape. A false
   rule is deleted, along with anything else resting on the same claim. It is
   never retuned or handed to a checker, since both would enforce the error more
   precisely.
1. **Could a tool enforce it?** Apply the bar in
   [Graduating](#graduating-conventions-into-tooling): delete if already
   enforced, mark superseded if not yet.
2. **Practice or tripwire?** Judge what the rule asks for, not how its Why is
   worded. A failure-framed Why is not evidence of a tripwire. Delete a rule
   whose only justification is that something broke once.
3. **Does it apply when it fires?** Injection happens on writes, so measure
   against real changes, not files at rest. Sample recent commits with
   `agent-apropos review <sha>~1..<sha> --format json`, which matches each
   changed file's path and its added lines the way the edit-time hooks match a
   write. Count each `(commit, file)` pair the rule matched as one firing. For
   each, judge whether the rule would have changed the edit or confirmed it
   was right. Then apply the bar for its kind:
   - A **steering** rule ("prefer Y over X") needs evidence both ways: at least
     one sampled change where it applied and one where it did not. Never
     applying makes it a dead letter. Always applying makes it an absolute
     prohibition, or a trigger too broad to discriminate.
   - A **positive practice** ("when in this territory, do it this way") should
     apply to at least half the sampled changes.

   A rule that misses its bar gets its `paths`/`contents` tightened and is
   re-sampled. It is deleted if it cannot be aimed, or if nothing applied even
   after widening the window (unless the trigger visibly names something that
   was renamed or moved: re-aim it).

Housekeeping that keeps reviews going:

- **Record the review date in the body** (`_Reviewed: 2026-01-31_`), on the
  line directly above `## Verify` (`review` would harvest it as a check if it
  sat below), not in frontmatter, where `agent-apropos lint` warns on unknown
  keys. Review oldest-first, with never-reviewed docs first and ties broken by
  last commit date. Write the line even on a "keep" verdict, or
  the same docs resurface every run.
- **Never defer for thin evidence.** Widen the sample window, then decide, and
  record the sample size so a reviewer can weigh it.
- **Let the pull request be the gate.** Deletions need no sign-off before they
  land on the branch, so the commit message carries every verdict's evidence and
  reasoning; once a file is gone, nothing else does.
- **Parallel reviewers stay read-only.** If you hand each rule to its own
  sub-agent, have them return verdicts only and make every edit yourself,
  one at a time, since separate deletions often touch the same linking doc.

```
Review the 10 least-recently-reviewed Layer 2 rules in docs/conventions/
(docs declaring paths: and/or contents: without skill: true). Order by the
trailing `_Reviewed: <date>_` line, never-reviewed first, ties broken by the
file's last commit date. The gates are described in the "Reviewing the
corpus" and "Graduating conventions into tooling" sections of
https://github.com/NEXL-LTS/agent-apropos/blob/main/docs/managing-conventions.md

For each rule, run gates 0-3 in order and stop at the first that fires:
0. Check every claim about external behaviour against the pinned dependency's
   docs or source; quote what you relied on. False -> delete.
1. Name a host tool and a detection that decides it from one file, or it is not
   automatable. Already enforced -> delete. Not yet -> superseded marker + an
   issue for the checker.
2. Strip the incident: no practice left -> delete.
3. Sample recent commits touching the rule's paths (any commits, for a
   content-only rule) with `agent-apropos review <sha>~1..<sha> --format json`;
   each (commit, file) pair it lists the rule against is one firing. Classify
   the rule as steering (needs >=1 applied and >=1 not applied) or positive
   practice (>=50% applied). Miss -> tighten
   paths/contents and re-sample; cannot be aimed or nothing applied -> delete.

Return one verdict per rule (false-premise | automatable | tripwire |
overmatching | keep) with the evidence: samples, counts, the named host. Then
apply each action, repair inbound links to deleted docs, update every reviewed
doc's `_Reviewed:` line (just above `## Verify`) to today, and run
`agent-apropos generate && agent-apropos lint`. Work on a branch, stage only
the files this review touched, and put every verdict's evidence in the commit message. If nothing
changed, report that instead of committing.
```

## Documenting linter exceptions

Every linter can be silenced, and every suppression is debt the change chose to
take on. Make that debt visible and keep the record honest:

- **One smell doc per exception, in the same change.** Name it for the smell,
  not the rule (`shared-mutable-cache.md`, not `no-global-state.md`). It
  records the checker and rule, the location(s), the justification, and at least
  one resolution attempt and why it failed. The suppression references the doc
  inline (or, for a config entry, in an adjacent comment), with a one-line reason
  of its own.
- **Delete the doc when the suppression goes**, in the same change, so the
  smells directory lists only live debt.
- **Enforce the mapping both ways.** A gate over added lines rejects a new
  suppression without a valid reference. A whole-tree gate fails a smell doc that
  no live suppression cites. Suppressions older than the practice can all
  cite one shared doc saying so, but a new suppression needs its own.
- **Push back on new smells in review.** Treat a new suppression as unwarranted
  until shown otherwise. Look for a sibling in the same file or component that
  handles the same situation without one, and propose at least one concrete
  resolution the doc never tried. An argument that the checker is wrong, or that
  the fix is inconvenient, does not settle it.
- **Know the gate's blind spots.** A suppression shape the gate cannot recognize
  makes its smell doc look permanently stale. Route the suppression through a
  shape the gate tracks, or document that checker as an explicit exception.

A Layer 3 skill to deliver it, e.g.
`docs/conventions/workflows/documenting-linter-exceptions.md`:

```
---
skill: true
description: "Use when about to silence a linter or checker, or remove a
  suppression, whether by a disable comment in code or an entry in its config."
---

Before suppressing, try to resolve the finding: restructure, use a different
API, extract, or narrow the suppression's scope. If it still can't be avoided,
add in the same change a smell doc at docs/smells/<smell-name>.md
naming the checker and rule, the location(s), the justification, and each
resolution attempt with why it failed. Reference the doc from the suppression
with a one-line reason. When you remove a suppression, delete its smell doc in
the same change.
```
