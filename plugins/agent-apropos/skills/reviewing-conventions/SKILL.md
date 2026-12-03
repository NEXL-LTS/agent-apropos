---
name: reviewing-conventions
description: Use when asked to review, audit, prune, or clean up an agent-apropos
  convention corpus, to judge each Layer 2 rule against four ordered gates and delete,
  re-aim, or keep it with recorded evidence.
---

# Reviewing the convention corpus

The corpus is worth loading only while every rule in it still earns the context
it spends. Unless told otherwise, review the 10 least-recently-reviewed Layer 2
rules in the conventions directory (`docs/conventions/` unless
`conventions_dir` is set in `agent-apropos.yml`, or in
`.cache/agent-apropos.yml` when the root file is absent): docs declaring `paths:` and/or `contents:` without
`skill: true`. Order by the `_Reviewed: <date>_` line, never-reviewed first,
ties broken by the file's last commit date.

Before judging, run `agent-apropos review <sha>~1..<sha> --format json` once for
each recent commit (go back far enough that every rule has a usable sample) and
keep the results. Each lists every rule matched per changed file, matching added
lines the way the edit-time hooks match a write.

For each rule, run the gates in order and stop at the first that fires. Each
rule gets exactly one verdict and one action.

- **Gate 0 — is it true?** Check every claim about a language, library or
  external API against the pinned version's docs or source, and quote what you
  relied on. That the code follows the rule proves nothing, because the rule is
  why it does. If false, delete it and anything resting on the same claim.
  Never retune it or hand it to a checker. Verdict: `false-premise`.
- **Gate 1 — could a tool enforce it?** Name a host tool and a detection that
  decides it from one file, or it is not automatable (see the
  `graduating-conventions` skill). If a tool already enforces it, delete it. If
  not yet, add a superseded marker and open an issue for the checker. Verdict:
  `automatable`.
- **Gate 2 — practice or tripwire?** Judge what the rule asks for, not how its
  Why is worded. Strip the incident away; if no practice is left, delete it.
  Verdict: `tripwire`.
- **Gate 3 — does it apply when it fires?** From the saved results, each
  `(commit, file)` pair listing the rule is one firing. Judge whether the rule
  would have changed or confirmed that edit. A **steering** rule ("prefer Y
  over X") needs at least one sampled change where it applied and one where it
  did not. A **positive practice** ("in this territory, do it this way") should
  apply to at least half. If it misses, tighten `paths`/`contents` and
  re-sample; re-aim a trigger naming something renamed or moved. If it can't
  be aimed or nothing applied, delete it. Verdict: `overmatching`.
- Otherwise: `keep`.

Housekeeping:

- **Never defer for thin evidence.** Widen the sample window, then decide, and
  record the sample size.
- **Write `_Reviewed: <today>_` directly above `## Verify` on every reviewed
  doc, even on `keep`**, or the same docs resurface every run. Below
  `## Verify`, `review` would list it as a check; in frontmatter, `lint` warns
  on the unknown key.
- **Parallel reviewers stay read-only.** If you hand rules to sub-agents, have
  them return verdicts only and make every edit yourself, one at a time.
- Repair inbound links to deleted docs, then run
  `agent-apropos generate && agent-apropos lint`.

Return one verdict per rule with its evidence: samples, counts, the named host.
Work on a branch, stage only the files this review touched, and put every
verdict's evidence in the commit message, since once a file is gone nothing
else carries it. If nothing changed, report that instead of committing.

If an `agent-apropos` command refuses because `conventions_dir` resolves outside
the repo, don't add `--allow-outside-repo` yourself: that refusal guards against
a repo's config steering writes outside the project. Tell the user which
directory the config names and re-run with the flag only once they confirm it.
