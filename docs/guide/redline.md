---
title: "redline"
description: "Show a row above the prompt only when your health command or the branch's CI is red, with Fix and Hide buttons."
order: 10
section: "Guides"
---

redline draws nothing while everything is green. The full reference is the mod's [README](../../mods/redline/README.md).

## Install

```bash
claude plugin install redline --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install redline --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure redline@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## What you see

One line in the theme's error colour above the prompt, with two buttons:

```text
Homelab: needs a look: web (unhealthy) · CI failing: lint +1 more     [Fix] [Hide]
```

Health comes first, then CI. Only failing parts are named. **Fix** puts a prompt in the box, without sending it, asking Claude to find the cause with read-only commands and propose a fix. **Hide** removes the row until what is red changes.

## What it watches

Every `everySeconds` and once at start, redline runs two optional commands in the session folder.

- **CI**: `gh pr checks --json name,state`. It needs the GitHub CLI signed in. A branch with no pull request counts as green. Failed, errored, timed-out and action-required checks count as red.
- **Health**: the command in `healthCommand`, a JSON list with no shell (`["my-status"]`). With no `healthOkPattern`, a non-zero exit is red and the row shows the last line of output. With a pattern, the output must match it on some line to be green. If the command cannot run with a pattern set, redline keeps the last answer and stays quiet.

```text title="Example for a status script whose last line reads 'needs a look: nothing' when all is well"
healthCommand    ["lab","status"]
healthOkPattern  needs a look: nothing$
healthLabel      Homelab
```

You know it worked when a failing check on your branch's pull request shows the row.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `watchCi` | on | watch the branch's pull request checks with `gh` |
| `healthCommand` | empty (off) | JSON list: your health command |
| `healthOkPattern` | empty | regex the output must match to count as healthy |
| `healthLabel` | `Health` | the word in front of the health line |
| `everySeconds` | 120 | how often to check |

## Cost and limits

No model calls. One `gh` call and one health command every `everySeconds`, while a session is open. It does not fix anything and does not watch Actions runs that have not reported yet.
