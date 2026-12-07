# Managing conventions

agent-apropos delivers conventions. This guide covers keeping them worth
delivering. It shows how to pull them out of an existing codebase, capture new
ones, write them well, move them into tooling once they are understood, and
prune the ones that no longer pay for their context.

Each workflow opens with the principles behind it. The procedures themselves
ship as skills in the agent-apropos plugin, so your agent picks the right one
up on its own. The layer model and frontmatter they rely on are defined in
[`docs/conventions/README.md`](conventions/README.md).

## Installing the skills plugin

The plugin lives in [`plugins/agent-apropos/`](../plugins/agent-apropos/) and
works alongside the binary: the binary delivers your conventions, the skills
help your agent maintain them.

| Skill | Workflow |
| --- | --- |
| `bootstrapping-conventions` | [Bootstrapping from an existing codebase](#bootstrapping-from-an-existing-codebase) |
| `capturing-a-learning` | [Capturing a learning](#capturing-a-learning) and [When a request breaks a convention](#when-a-request-breaks-a-convention) |
| `writing-a-convention` | [Writing a rule](#writing-a-rule) |
| `graduating-conventions` | [Graduating conventions into tooling](#graduating-conventions-into-tooling) |
| `reviewing-conventions` | [Reviewing the corpus](#reviewing-the-corpus) |

Claude Code:

```
/plugin install agent-apropos --marketplace NEXL-LTS/agent-apropos
```

On Claude Code before 2.1.275, which lacks `--marketplace`, add the marketplace
first:

```
/plugin marketplace add NEXL-LTS/agent-apropos
/plugin install agent-apropos@agent-apropos
```

GitHub Copilot CLI:

```sh
copilot plugin marketplace add NEXL-LTS/agent-apropos
copilot plugin install agent-apropos@agent-apropos
```

Codex CLI: add the marketplace, then install `agent-apropos` from `/plugins`
inside `codex`:

```sh
codex plugin marketplace add NEXL-LTS/agent-apropos
```

OpenCode has no plugin marketplace for skills; copy them into its global skills
directory:

```sh
git clone --depth 1 https://github.com/NEXL-LTS/agent-apropos /tmp/agent-apropos
mkdir -p ~/.config/opencode/skills
cp -R /tmp/agent-apropos/plugins/agent-apropos/skills/. ~/.config/opencode/skills/
```

## Principles

- **The most deterministic trigger wins.** File guidance under the cheapest
  mechanism that reliably fires it: tooling > path > content > intent >
  always-loaded. Guidance that fires at the wrong moment, or always, gets
  skimmed.
- **A convention teaches a practice, not a tripwire.** It says how good code is
  written here. Catching one specific past failure is a test's job, or a
  linter's. The deciding question: *would this rule still be worth writing in a
  codebase where the bug had never happened?*
- **Prose comes first, tooling second.** Once a rule is well understood, move it
  into a linter or generator and delete its prose. Rules move one way, from docs
  into tooling.
- **A rule should apply wherever it fires.** A rule injected into edits it has
  no bearing on trains agents to skim everything that is injected.
- **Prose about code goes stale, and the code is right.** Verify every
  checkable claim before committing it. When a claim and the code disagree,
  correct or delete the claim in the same change, never as a follow-up.
- **Nothing is silently dropped.** Moving, merging and deleting guidance leaves
  a record of where each piece went and why.

## Bootstrapping from an existing codebase

Most repos are not starting from zero. Their conventions exist already, scattered
across a README, a wiki, ADRs, linter config, and people's heads. Restructuring
them is a one-time migration, and a migration done well has two properties:
nothing is lost, and nothing is kept just because it was there.

- **Keep a migration record.** A reference-only doc (no frontmatter) in
  `docs/conventions/` listing every source, where its content went, and every
  deletion with its reason. A reason is one of moved to tooling (name the
  checker), merged as a duplicate, dropped as stale or contradicting a sibling
  rule, or kept as reference. Reviewers can then check the migration instead
  of trusting it.
- **Leave a stub where each old guide was** pointing at its new home. Delete the
  stubs only once the migration record accounts for every rule they carried:
  confirmed to exist as a convention, or recorded as moved to tooling, merged,
  or dropped with its reason.
- **Don't migrate description.** Component overviews, folder tours and config
  tables are not rules. They stay with the code or in history.
- **Be precise about partial handovers.** When a checker covers only part of a
  rule, say so and keep the residual judgment as a (narrower) rule. "Moved to
  tooling" must mean the tool really enforces all of it.
- **Protect the root file's budget.** Leave a practice out of Layer 1 if it is
  not universal, even when it has no trigger elsewhere.

After `agent-apropos init`, ask your agent to bootstrap the conventions; the
[`bootstrapping-conventions`](../plugins/agent-apropos/skills/bootstrapping-conventions/SKILL.md)
skill carries the procedure.

## Capturing a learning

Guidance that lives only in a conversation or a PR thread is invisible to the
next session, so the same correction recurs. A correction is also the best
source of a new convention you will get. It records a mistake that really
happened, not a rule someone guessed might matter. Learnings arrive from review
comments, a user saying "do it differently", a debugging discovery, a repeated
mistake, or "we should always X".

- **Decide whether it belongs at all.** Strip the incident away. If a practice
  remains, capture it and write its Why as the reason the practice is better
  code, not as the story of what broke. If nothing transferable remains, write a
  test or a lint rule instead, and capture nothing.
- **Classify it** in this order: tooling, universal, path, content, intent, or
  not at all (see
  [Classifying an instruction](conventions/README.md#classifying-an-instruction)).
  If a checker exists but is off, see
  [Graduating](#graduating-conventions-into-tooling) rather than writing prose
  around it. Add a `contents` regex to a `paths` rule so it fires only on edits
  that touch the construct.
- **Extend before you add.** If a doc already covers the concern, extend it.
  Never create a near-duplicate.
- **Fix and improve in the same change.** Before making a corrective fix (a bug,
  a review comment, a failed test), ask whether it reveals a rule to document
  or a tool to build that would prevent the whole class of problem. If so, ship
  that with the fix, not as a follow-up.

The
[`capturing-a-learning`](../plugins/agent-apropos/skills/capturing-a-learning/SKILL.md)
skill makes the agent do this unprompted.

## When a request breaks a convention

When a user asks for something a documented convention forbids, neither
silently comply nor silently refuse. Either way the convention and actual
practice drift apart without anyone deciding they should. Treat the request as a
review of that convention, and record the outcome as in
[Capturing a learning](#capturing-a-learning). This applies to every task, so it
belongs in the root file:

```
- Treat a request that contradicts a convention as a review of it. Say which
  convention it breaks and what that convention protects, check the user still
  wants to go ahead, then decide together whether the rule should change, gain
  an explicit exception, or stay, and write that decision down before the
  session ends.
```

Treat generator output that looks wrong the same way. Say so, then take the
generator's documented exception or change the generator. The
`capturing-a-learning` skill covers this case too.

## Writing a rule

The hook injects the whole file at edit time, so every line spends the agent's
attention, and when the rules matching one edit exceed agent-apropos's
injection cap each is cut to its first paragraph. Lead with the rule itself:
one concern per file, as short as that concern allows, stating **what** to do,
**why** it is better code, and a `## Verify` checklist that
`agent-apropos review` harvests line by line.

The template and authoring rules live in the
[`writing-a-convention`](../plugins/agent-apropos/skills/writing-a-convention/SKILL.md)
skill. Several of them are also worth wiring as Layer 2 rules on your own docs
(e.g. `paths: ["docs/conventions/**/*.md"]`), so they arrive whenever an agent
writes a convention even without the plugin.

## Graduating conventions into tooling

Prose is a convention's *starting* form. Once a rule is well understood, move
it into something that enforces it. That is a linter rule (existing or custom),
or a generator for rules about producing new files. The bar for
"could a tool enforce this" has to be strict, or anything can be argued into a
custom lint rule:

- **Decidable from one file.** A checker can decide it from a single file's
  syntax tree or text, without cross-file resolution, type inference beyond what
  the tool already does, or judgment about intent or naming.
- **A named host and a detection.** Name the concrete tool (an existing rule, a
  new custom rule, a CI script) *and* what it would match on. A rule that cannot
  name both is not automatable and stays prose.

Then act on where the checker stands:

- **Already enforced** (the rule exists and is on). The doc is redundant, so
  delete it and repair inbound links.
- **Available but off:** if the tree already passes it, or a small fix makes it
  pass, turn it on in this change and delete the doc.
- **Not yet enforced** (turning it on needs real work, or the checker has to be
  written). Open an issue or spec for the checker, one per convention, whose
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

Periodically ask your agent to propose graduations; the
[`graduating-conventions`](../plugins/agent-apropos/skills/graduating-conventions/SKILL.md)
skill walks every rule through these outcomes and reports before changing
anything.

## Reviewing the corpus

Rules accumulate. The corpus is worth loading only while every rule in it still
earns the context it spends, so review Layer 2 rules periodically against four
gates, in order, stopping at the first that fires. Each rule gets exactly one
verdict and one action.

0. **Is it true?** Where a rule asserts how a language, library or external API
   behaves, check the claim against the pinned version's documentation or source.
   That the code already follows the rule proves nothing, because the rule is
   why it does. Delete a false rule, and anything resting on the same claim. Never
   retune it or hand it to a checker; that only enforces the error more
   precisely.
1. **Could a tool enforce it?** Apply the bar in
   [Graduating](#graduating-conventions-into-tooling). Delete the rule if a tool
   already enforces it, and mark it superseded if not yet.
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
   - A **steering** rule ("prefer Y over X") needs evidence both ways, with at
     least one sampled change where it applied and one where it did not. Never
     applying makes it a dead letter. Always applying makes it an absolute
     prohibition, or a trigger too broad to discriminate.
   - A **positive practice** ("when in this territory, do it this way") should
     apply to at least half the sampled changes.

   If the rule misses its bar, tighten `paths`/`contents` and re-sample. If it
   can't be aimed, or nothing applies even over a wider window, delete it. If
   the trigger names something that was renamed or moved, re-aim it.

Housekeeping that keeps reviews going:

- **Write `_Reviewed: <date>_` directly above `## Verify`, even on a keep
  verdict**, or the same docs resurface every run. Below `## Verify`, `review`
  would list it as a check; in frontmatter, `lint` warns on the unknown key.
- **Never defer for thin evidence.** Widen the sample window, then decide, and
  record the sample size so a reviewer can weigh it.
- **Let the pull request be the gate.** Deletions need no sign-off before they
  land on the branch, so the commit message carries every verdict's evidence and
  reasoning; once a file is gone, nothing else does.
- **Parallel reviewers stay read-only.** If you hand each rule to its own
  sub-agent, have them return verdicts only and make every edit yourself,
  one at a time, since separate deletions often touch the same linking doc.

The
[`reviewing-conventions`](../plugins/agent-apropos/skills/reviewing-conventions/SKILL.md)
skill runs these gates over the least-recently-reviewed rules and commits the
verdicts with their evidence.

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
  no live suppression cites.
- **Push back on new smells in review.** Treat a new suppression as unwarranted
  until shown otherwise. Look for a sibling in the same file or component that
  handles the same situation without one, and propose at least one concrete
  resolution the doc never tried. An argument that the checker is wrong, or that
  the fix is inconvenient, does not settle it.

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
