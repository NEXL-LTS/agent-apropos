---
name: graduating-conventions
description: Use when asked which conventions could move into a linter, formatter, or
  generator, or when a convention doc may already be enforced by tooling, to propose
  graduating prose rules out of docs/conventions/.
---

# Graduating conventions into tooling

Prose is a convention's starting form. Once a rule is well understood, move it
into something that enforces it: a linter rule (existing or custom), or a
generator for rules about producing new files. Rules move one way, from docs
into tooling.

The bar for "could a tool enforce this" is strict, or anything can be argued
into a custom lint rule:

- **Decidable from one file.** A checker can decide it from a single file's
  syntax tree or text, without cross-file resolution, type inference beyond
  what the tool already does, or judgment about intent or naming.
- **A named host and a detection.** Name the concrete tool (an existing rule, a
  new custom rule, a CI script) *and* what it would match on. A rule that
  cannot name both stays prose.

Read every file in the conventions directory (`docs/conventions/` unless
`conventions_dir` is set in `agent-apropos.yml`, or in
`.cache/agent-apropos.yml` when the root file is absent), including `workflows/`. Weigh first the
docs that say "always", "never", "must", or "must not": they signal a hard,
mechanically checkable constraint. For each convention, stop at the first that
fits:

1. **Already enforced** by an existing rule that is on: the doc is redundant.
   Recommend deleting it and repairing inbound links.
2. **Available but off:** say whether the tree already passes it. If so, or a
   small fix makes it pass, recommend turning it on and deleting the doc.
3. **Not yet enforced** but a new or newly enabled rule could: name the host
   and sketch the detection. Recommend an issue for the checker (one per
   convention, its scope including deleting the doc) and a superseded marker
   on the doc, which **keeps firing** until the checker ships.
4. **About scaffolding new files** rather than restricting existing code: a
   generator candidate. Describe what it would emit.
5. **Partially enforceable:** say which part a checker takes and what judgment
   remains as a narrower rule.
6. **Otherwise** it genuinely requires judgment: leave it as prose.

The superseded marker goes just above the doc's `## Verify` heading (and above
any `_Reviewed:` line):

```markdown
**Superseded by:** <link to the issue or spec>. A deterministic check replaces
this rule; delete this doc when it ships.
```

A marker is a claim, so check it: if the checker has shipped, recommend
deleting the doc; if the linked issue is gone or abandoned, recommend clearing
the marker and reviewing the rule from the start.

Unless the user asked you to implement, don't edit or delete anything. List
each convention with your recommendation and reasoning so the user can review
before the lint rule or generator is built and the prose retired.
