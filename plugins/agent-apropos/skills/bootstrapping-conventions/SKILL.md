---
name: bootstrapping-conventions
description: Use when asked to bootstrap, migrate, or restructure a repo's existing
  conventions (README, wiki, ADRs, linter config, code patterns) into agent-apropos's
  layered docs/conventions/ structure, typically right after `agent-apropos init`.
---

# Bootstrapping conventions from an existing codebase

Restructuring a repo's existing guidance is a one-time migration. Done well,
nothing is lost, and nothing is kept just because it was there.

Find the conventions directory first: `docs/conventions/`, unless
`conventions_dir` is set in `agent-apropos.yml`, or in
`.cache/agent-apropos.yml` when the root file is absent. Every path below means that
directory; rules written anywhere else are never indexed or delivered.
If that directory is an absolute path or a `../` path that leaves the repo,
stop before writing anything there: tell the user which directory the config
names and continue only once they confirm it. Read its
`README.md` to learn the three-layer model: root file, scoped rules, intent
skills. Use the `writing-a-convention` skill for the shape of each
doc you draft.

Then survey the repo's existing documentation (README, wiki exports, ADRs, code
comments, linter config) plus any patterns you can infer from the code itself.
For each distinct convention you find:

- **Classify it** by asking, in order, and stop at the first yes:
  1. Can a linter or formatter enforce it? Name the rule and write no prose.
  2. Does it apply to every task? It goes in the root file (`AGENTS.md`).
  3. Is it decided by file location? Layer 2, `paths:`.
  4. By a code construct? Layer 2, `contents:`.
  5. Only by task intent? Layer 3 skill, under `workflows/`.
  6. None of these, or stale? Drop it.
- **Keep only practices**: something worth writing even in a codebase where
  the incident behind it never happened. Leave out one-off tripwires and
  descriptions of how the code is laid out (component overviews, folder
  tours, config tables).
- **Draft it** as a new file in the conventions directory (or its
  `workflows/` subdirectory for Layer 3 skills) with the right YAML
  frontmatter, stating what the rule is, why it is better code, and a
  verification criterion.
- **Be precise about partial handovers.** When a checker covers only part of
  a rule, say so and keep the residual judgment as a narrower rule. "Moved to
  tooling" must mean the tool enforces all of it.
- **Protect the root file's budget.** Leave a practice out of the root file if
  it is not universal, even when it has no trigger elsewhere.

Don't invent conventions that aren't actually followed here.

Record every source in `MIGRATION.md` in the conventions directory, a reference-only doc
(no frontmatter): where each piece went, and the reason for each piece you
dropped, merged, or moved to tooling. A reason is one of: moved to tooling (name
the checker), merged as a duplicate, dropped as stale or contradicting a sibling
rule, or kept as reference.

Replace each old guide with a stub pointing at its new home rather than
deleting it. A stub goes only once `MIGRATION.md` accounts for every rule it
carried: confirmed to exist as a convention, or recorded as moved to tooling,
merged, or dropped with its reason.

Finish by listing every file you created or changed so the user can review it,
then run `agent-apropos generate && agent-apropos lint` and fix anything
flagged.

If an `agent-apropos` command refuses because `conventions_dir` resolves outside
the repo, don't add `--allow-outside-repo` yourself: that refusal guards against
a repo's config steering writes outside the project. Tell the user which
directory the config names and re-run with the flag only once they confirm it.
