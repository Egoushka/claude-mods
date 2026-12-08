---
title: "replay"
description: "Step through the file changes of a session turn by turn, each drawn as a unified diff, with /replay."
order: 11
section: "Guides"
---

replay records every file change Claude makes and lets you scrub through them. The full reference is the mod's [README](../../mods/replay/README.md).

## Install

```bash
claude plugin install replay --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install replay --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure replay@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## Use it

Run `/replay`. The pane header reads `◀ turn 4 (3 of 7) ▶`. The arrows (keys `p` and `n` when the pane has focus) move between turns that changed a file, and the numbered strip jumps to a turn. Below it, each change of that turn is a file name with `+added −removed` and its unified diff.

You know it worked when, after Claude edits a file, `/replay` shows that file's diff.

## What is recorded

Every successful `Edit`, `Write` and `MultiEdit`. The file is read just before the tool runs and again just after, so the diff shows what is on disk, not what the model asked for. A new file shows as all additions. A denied or failed call is not recorded. A turn is one prompt; edits by subagents count toward the turn that started them. `/clear` empties the record.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `maxChanges` | 100 | the last N changes are kept in memory |
| `maxDiffChars` | 12000 | a bigger diff keeps its first hunks and says how many it left out |

## Cost and limits

No model calls. Two file reads and one stat per edit.

- A file over 4 MiB, or one that cannot be read, is listed with a note and no diff.
- Edits made by Bash (`sed -i`, a formatter, a generator) are not seen.
- The record lives in session state and is gone when the session ends. Use `git` for history.
