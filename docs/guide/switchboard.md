---
title: "switchboard"
description: "See your other Claude Code sessions at a glance: a row when one waits on you, and /board to list them all."
order: 14
section: "Guides"
---

switchboard tells you which of your open sessions is waiting for you. The full reference is the mod's [README](../../mods/switchboard/README.md).

## Install

```bash
claude plugin install switchboard --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install switchboard --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure switchboard@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## What you see

**The row.** Above the prompt, only while another session has waited on you for `minWaitSeconds` or more:

```text
2 sessions need you: infra · deploy 3m, web · fix-login 41s     [Open]
```

When nobody waits, nothing is drawn. Names are `repo · branch`. **Open** shows the pane.

**The pane.** `/board` opens a pane titled "Sessions" with one line per live session: the ones that need you first, then working, then done.

```text
● infra · deploy   needs you   3m  ctx 41%
● web · fix-login  working    12m  ctx 70%
● app · main       done        5m  ctx 12%  this one
```

With no other session it says "No other sessions are running." You know it worked when `/board` lists your current session as `this one`.

## States

- **needs you**: a tool call is waiting for your approval, or the model asked you a question.
- **working**: from the moment you send a prompt until the turn ends.
- **done**: the turn has ended and the session waits for your next prompt.

Subagents do not change the state.

## How it knows

Each session writes one small JSON file, `<session id>.json`, into a shared folder (`~/.claude/switchboard` unless you set `dir`) every 15 seconds and when its state changes, and reads the other files. A file not refreshed for 90 seconds counts as gone. Files older than a day are deleted by whichever session runs next. The file holds the session id, the `repo · branch` name, the state, timestamps and the context percentage. No prompts, paths or tool output. Nothing is sent anywhere.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `dir` | empty (`~/.claude/switchboard`) | the shared folder; sessions with the same folder see each other |
| `showBand` | on | the row above the prompt; off leaves only `/board` |
| `minWaitSeconds` | 30 | how long a session must wait before it shows in the row |

## Cost

No model calls. One `git rev-parse` and one small file write per session every 15 seconds, plus a read of the other sessions' files.
