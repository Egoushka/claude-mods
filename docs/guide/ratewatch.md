---
title: "ratewatch"
description: "Get one toast when your 5-hour or weekly usage window passes 80%, with the sessions that spent the most."
order: 8
section: "Guides"
---

ratewatch shows one toast, once per window, when a usage window passes a percentage. The full reference is the mod's [README](../../mods/ratewatch/README.md).

## Install

```bash
claude plugin install ratewatch --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install ratewatch --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure ratewatch@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## What you see

A toast for 20 seconds, such as:

```text
Usage: 5-hour limit 82% used, resets in 1h 20m. Spent so far: infra $12.50, app $3.00 (this one).
```

- The windows are the ones your plan reports: the 5-hour limit, the weekly limit, and a gateway's spend limit. Two that pass together share one toast.
- It fires the first time a window is over the line, not on every response. When a window resets it can warn again.
- "Spent so far" lists up to three live sessions, the biggest first. It is each session's total cost, not its share of the window.
- Off a subscription there are no windows, so nothing appears.

Nothing else is drawn: no band, no pane, no status entry. You know it works when the toast appears after a window passes the line.

## How it knows

After every response the engine reports the windows. Each session also writes one small JSON file, `<session id>.json`, into a shared folder (`~/.claude/ratewatch` unless you set `dir`) at most every 30 seconds, with its id, the repo folder name, its cost so far and the time. The toast reads files refreshed in the last 10 minutes. No prompts, paths or tool output are written, and nothing is sent anywhere.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `percent` | 80 | warn when a window passes this (10 to 100) |
| `share` | on | write and read the cost files; off leaves only this session's cost and writes nothing |
| `dir` | empty (`~/.claude/ratewatch`) | the shared folder; sessions with the same folder see each other |

## Cost and limits

No model calls. It does not slow, stop or switch the model near the limit; it only tells you. Context size is a different thing: see [thrift](thrift.md).
