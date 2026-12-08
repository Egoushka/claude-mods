---
title: "recall"
description: "Give Claude context you would retype: memory recall per prompt, smarter @-mentions, repeated corrections, a friction log."
order: 9
section: "Guides"
---

recall has five parts, each on its own switch. The full reference is the mod's [README](../../mods/recall/README.md).

## Install

```bash
claude plugin install recall --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install recall --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure recall@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## Memory recall

On every prompt you type, recall calls a memory MCP tool with your prompt and adds the answer to what the model reads. It does nothing while `memoryServer` is empty. The call is cut off after 3 seconds, so a slow server never stalls a prompt. Prompts with fewer than `minWords` words skip recall. With `showMemoryRow` on, a row above the prompt shows "N memories" with a **Show** button.

```text title="Example settings for a server named memory"
memoryServer  memory
recallTool    recall
recallArgs    {"query": "{{query}}"}
```

`{{query}}` is replaced in every string of `recallArgs`. The answer is read as a JSON list (or an object with `results`, `memories` or `items`), or else as paragraphs and bullets, and capped at `maxChars`.

## Smart @-mentions

For `@file`, recall adds the file's last 5 commits, likely test files, and up to 8 files that mention its name. Outside a git repo it adds nothing. Name matching is a heuristic, so a common word as a file name makes the list noisy.

## Correction harvester

After each prompt, a Haiku call asks whether you are correcting the assistant. A correction is stored per project as one line. When a later correction matches an earlier one, a row shows `Rule candidate: <summary>` with **Draft rule** (asks Claude to propose an edit to `instructionsFile` and wait for your confirmation) and **Dismiss**. The mod never writes your instructions file itself.

## Friction log

It records tool calls denied, a call that errors a 2nd and a 5th time in a row, corrections, and interrupted turns. `/friction` opens the log (the last 200 per project). Set `frictionFile` to append markdown lines to a file as well.

## Selection verbs

Select text with the mouse, then run `/verify` or `/why` (each puts a quoted request in the prompt box for you to edit) or `/remember` (saves the selection). `/remember some text` saves the text you typed.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `memoryServer` | empty (off) | MCP server name as `/mcp` lists it |
| `recallTool`, `recallArgs` | `recall`, `{"query": "{{query}}"}` | tool and a JSON template |
| `maxChars` | 2000 | memory text added per prompt |
| `showMemoryRow` | off | show the "N memories" row |
| `minWords` | 6 | prompts with fewer words skip recall |
| `smartMentions` | on | the @-mention context |
| `harvestCorrections` | on | the correction harvester |
| `instructionsFile` | `CLAUDE.md` | target of a drafted rule |
| `frictionFile` | empty | markdown file for friction lines |
| `retainServer`, `retainTool`, `retainArgs` | empty, `retain`, `{"content": "{{text}}"}` | where `/remember` saves; empty server keeps notes in the plugin store |

## Cost

- Memory recall: one MCP call per typed prompt, plus up to `maxChars` of extra input tokens.
- @-mentions: four short `git` commands per mention.
- Correction harvester: one Haiku classification per prompt of 13 or more characters once the assistant has spoken, plus one or two more calls on a correction. Turn it off with `harvestCorrections`.
- Friction log and selection verbs: no model calls.

## Limits

- Slash commands, queued prompts and plugin-sent prompts are not recalled for or classified.
- `/verify`, `/why` and `/remember` read the mouse selection, which the engine reports only in the fullscreen terminal and the desktop app. Elsewhere they say nothing is selected.
- Permission denials reach the log through a `classic.PermissionDenied` hook, which an organization-managed Claude Code skips for plugins you install yourself.
