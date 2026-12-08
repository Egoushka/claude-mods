---
title: "rival"
description: "Get a quiet second review: after a turn that changes files, a read-only subagent looks for correctness bugs in the diff."
order: 12
section: "Guides"
---

rival runs a read-only reviewer in the background and shows its findings above the prompt. The full reference is the mod's [README](../../mods/rival/README.md).

## Install

```bash
claude plugin install rival --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install rival --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure rival@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## What you see

After a turn that changed enough files, a row says `rival: 2 findings` with three buttons:

- **Show** opens a pane listing each finding as `file:line`, a concrete failure scenario and a confidence.
- **Fix these** submits a prompt that quotes the findings and asks Claude to verify each and fix only the real ones.
- **Dismiss** hides the row.

You know it worked when an edit of 20 or more lines (the default `minLines`) is followed by a row, or by nothing if the reviewer found no bug at or above `minConfidence`.

## How it runs

At the end of a main-loop turn, rival hashes `git diff HEAD --stat`. A changed hash with at least `minLines` changed lines starts a background review. There is one review at a time, at most one per `cooldownMinutes`, and an unchanged diff is never reviewed twice.

The reviewer is a subagent named `rival:reviewer` with Read, Grep, Glob and Bash. It asks for correctness bugs only, not style, naming or tests. While it runs, its Bash is limited to `git diff`, `git log` and `git show`, and any other tool is refused. The main model cannot dispatch it.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `enabled` | on | turn reviews off without uninstalling |
| `model` | `sonnet` | alias or id the reviewer runs on |
| `minLines` | 20 | skip diffs with fewer changed lines |
| `cooldownMinutes` | 10 | minutes between reviews; 0 reviews every changed turn |
| `minConfidence` | 50 | drop findings rated lower (0 to 100) |

## Cost

> [!WARNING]
> Every qualifying turn is one extra subagent run on `model`, billed to you, with its own prompt. The mod's README estimates 20,000 to 80,000 input tokens per review on a mid-size change; those figures are estimates, not measurements.

To cut it, raise `minLines` or `cooldownMinutes`, pick a cheaper `model`, or set `enabled` to off.

## Limits

- The diff is `git diff HEAD`, so untracked files are not in it. Outside a git repository nothing happens.
- Treat a finding as a lead. **Fix these** asks Claude to verify before it edits.
- The Bash restriction is a best-effort pattern check.
