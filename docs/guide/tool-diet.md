---
title: "tool-diet"
description: "Move tools you never use behind ToolSearch so their schemas stop riding along on every turn."
order: 16
section: "Guides"
---

tool-diet moves the tools you name behind ToolSearch: the model sees only their names and loads a schema when it wants the tool. Nothing is removed. A moved tool still works, with one extra lookup the first time. The full reference is the mod's [README](../../mods/tool-diet/README.md).

## Install

```bash
claude plugin install tool-diet --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install tool-diet --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure tool-diet@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## Choose tools

Set `tools` to comma-separated tool names. A trailing `*` matches a prefix. `ToolSearch` itself is never moved.

```text title="Example tools setting"
Workflow, Artifact, ScheduleWakeup, mcp__homelab__umami_*
```

Pick names from your own usage, not a guess. A tool the model reaches for every day costs a lookup each session. With `tools` empty, the mod does nothing.

## Check the effect

There is no row, pane or toast. Measure with `/context`:

1. In a fresh session run `/context` and note the tools figure.
2. Set `tools`, then run `/reload-plugins` or start a new session.
3. Run `/context` again. The tools section should be smaller.

The mod's README suggests uninstalling it if the difference is under about 5,000 tokens.

## What is not verified

Claude Code already places every MCP server's tools behind ToolSearch, so listing `mcp__…` tools mostly saves nothing. The README's estimate of roughly 10,000 tokens a session from moving `Workflow`, `Artifact` and `ScheduleWakeup` comes from description length and is not a measured result.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `tools` | empty (the mod does nothing) | comma-separated tool names to move behind ToolSearch |

## Cost

No model calls. Changing the list rewrites the prompt cache once, on the next turn.
