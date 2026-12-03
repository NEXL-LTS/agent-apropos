---
name: capturing-a-learning
description: Use when you are corrected or learn something mid-task (review feedback,
  a user asking for a different approach, a bug you tracked down, a repeated mistake),
  or a request contradicts a documented convention, to decide whether it should
  become a convention, a test, or a lint rule.
---

# Capturing a learning

Guidance that lives only in a conversation or a PR thread is invisible to the
next session, so the same correction recurs. A correction is also the best
source of a new convention: it records a mistake that really happened, not a
rule someone guessed might matter.

Before applying the fix, ask: **would this rule still be worth writing in a
codebase where this mistake had never happened?**

- **No:** apply the fix only. If the mistake could recur, add a test or lint
  rule. Capture no prose.
- **Yes:** classify it, stopping at the first that fits:
  1. A linter or formatter could enforce it: configure the linter and write no
     prose. If the checker exists but is off, use the `graduating-conventions`
     skill rather than writing prose around it.
  2. It applies to every task: the root file.
  3. It is decided by a path, or by a code construct: a Layer 2 rule. Add a
     `contents` regex to a `paths` rule so it fires only on edits that touch
     the construct.
  4. Only task intent decides it: a Layer 3 skill.

If the conventions directory (`conventions_dir` in `agent-apropos.yml`, or
`.cache/agent-apropos.yml`) is an absolute path or a `../` path that leaves the repo,
stop before writing anything there: tell the user which directory the config
names and continue only once they confirm it.

**Extend before you add.** If a doc already covers the concern, extend it.
Never create a near-duplicate. Write the Why as the reason the practice is
better code, not as the story of what broke. Use the `writing-a-convention`
skill for the doc's shape.

**Fix and improve in the same change.** Land the convention or tool in the
same change as the fix, never as a follow-up. Run
`agent-apropos generate && agent-apropos lint` before committing.

If an `agent-apropos` command refuses because `conventions_dir` resolves outside
the repo, don't add `--allow-outside-repo` yourself: that refusal guards against
a repo's config steering writes outside the project. Tell the user which
directory the config names and re-run with the flag only once they confirm it.

## When a request breaks a convention

Neither silently comply nor silently refuse: either way the convention and
actual practice drift apart without anyone deciding they should. Treat the
request as a review of that convention:

1. Say which convention it breaks and what that convention protects.
2. Check the user still wants to go ahead.
3. Decide together whether the rule should change, gain an explicit exception,
   or stay, and write that decision down before the session ends.

Treat generator output that looks wrong the same way: say so, then take the
generator's documented exception or change the generator.
