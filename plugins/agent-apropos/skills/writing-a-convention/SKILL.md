---
name: writing-a-convention
description: Use when writing or editing an agent-apropos convention doc (a file under
  docs/conventions/), to give it the shape the edit-time hooks and
  `agent-apropos review` expect and keep every line worth the context it spends.
---

# Writing a convention

The hook injects the whole file at edit time, so every line spends the agent's
attention. When the rules matching one edit together exceed agent-apropos's
injection cap, each is cut to its first paragraph, so lead with the rule
itself. One concern per file, as short as that concern allows.

Write into the conventions directory: `docs/conventions/`, unless
`conventions_dir` is set in `agent-apropos.yml`, or in
`.cache/agent-apropos.yml` when the root file is absent. If that directory is an absolute path or a `../` path that leaves the repo,
stop before writing anything there: tell the user which directory the config
names and continue only once they confirm it.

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

- **Teach a practice, not a tripwire.** Mention a failure only where it
  sharpens the Why. A rule whose Why needs the incident to make sense belongs
  in a test or a lint rule instead.
- **Guide, don't describe.** State a practice another codebase could adopt. A
  tour of classes, or a copy of constants, field lists or route tables, goes
  stale as soon as the code moves. Name the file that holds them instead. Cite
  a local example to illustrate, never as the rule.
- **Show the shape in code.** For a rule about code shape, include a minimal
  labelled anti-pattern block (`❌ Avoid`), plus a `✅ Prefer` block when the
  fix is not just deleting the bad. Purely procedural rules can skip examples.
- **Use placeholder names in examples** (`Record`, `details`), not real domain
  symbols. A real name goes stale silently and implies the pattern belongs to
  that one class. Framework symbols, file paths and verbatim commands keep
  their real spelling.
- **Name the counter-examples.** Before writing "don't do X", search the
  codebase for X. If a valid use exists, state the exception ("except in Y,
  where X is intentional because Z") instead of a blanket rule.
- **Aim the trigger.** A rule should apply wherever it fires; one injected
  into edits it has no bearing on trains agents to skim everything injected.
- **Verify every checkable claim** against the code before committing it. When
  a claim and the code disagree, the code is right: correct or delete the
  claim in the same change.
- **Don't number headings or items used as identifiers.** Inserting one forces
  renumbering everything after it. Keep numbers for procedures whose order is
  the meaning.

Run `agent-apropos generate && agent-apropos lint` after editing.

If an `agent-apropos` command refuses because `conventions_dir` resolves outside
the repo, don't add `--allow-outside-repo` yourself: that refusal guards against
a repo's config steering writes outside the project. Tell the user which
directory the config names and re-run with the flag only once they confirm it.
