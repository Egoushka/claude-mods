---
title: "ledger"
description: "Count active hours per repo with a /hours pane and CSV export, and draft a post when you merge a pull request."
order: 7
section: "Guides"
---

ledger counts the time you spend in sessions per repo, and can draft a short post when a pull request merges. The full reference is the mod's [README](../../mods/ledger/README.md).

## Install

```bash
claude plugin install ledger --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install ledger --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure ledger@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## Hours

Time counts as active in two ways: the length of each turn, and the gap between the end of one turn and your next prompt when that gap is shorter than `idleMinutes`. A longer gap is a break and counts for nothing. Time is keyed by the repo root (the session folder outside a repo) and the local day.

Run `/hours`. The pane shows today, this week (from Monday) and this month per repo, and a total. **Copy CSV** (Export CSV when `csvPath` is set) writes `repo,day,hours` rows to `csvPath`, or copies them to the clipboard when no path is set. With `hourlyRate` and `monthlyGoal` both above 0, the pane starts with a goal line such as `Oct: 42h ≈ 31.5k UAH of 60k`.

You know it worked when `/hours` lists your repo after a turn.

## Build in public

When a `gh pr merge` Bash call succeeds, ledger reads the pull request with `gh pr view --json title,body,url,state`. If it is merged and the repo's `owner/name` or folder matches `publicRepos`, one model call writes a short post: what shipped, why it matters. It lands in `draftsDir` as `<timestamp>-<title>.md`, and a toast gives the path. Each pull request is drafted once. Drafting needs both `publicRepos` and `draftsDir`.

Nothing is posted anywhere. The draft is a file for you to edit and publish.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `idleMinutes` | 10 | a gap under this counts as active |
| `csvPath` | empty | file for the CSV export; empty copies to the clipboard |
| `hourlyRate` | 0 | money per hour for the goal line |
| `currency` | `USD` | label on the goal line |
| `monthlyGoal` | 0 | income goal per month; 0 turns the goal line off |
| `publicRepos` | empty (off) | regex over `owner/name` and the repo folder, such as `^my-org/` |
| `draftsDir` | empty (off) | folder for drafted posts |
| `draftModel` | `haiku` | model that writes the draft |

## Cost and limits

Hours are local. Each draft is one model request (at most 400 output tokens; the pull request's title and the first 4000 characters of its description as input), plus a `gh pr view` call.

- The idle rule is a heuristic. Thinking time inside one turn counts.
- Two sessions in one repo at once each count their own turns, so overlapping time is added twice.
- Two sessions writing at the same instant can lose one update.
- A merge done outside Claude Code is not seen.
