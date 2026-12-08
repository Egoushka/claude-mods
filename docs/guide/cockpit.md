---
title: "cockpit"
description: "A live pane for cost, context, git, PR checks, your own gauges, an inbox for other sessions, and an away summary."
order: 4
section: "Guides"
---

cockpit opens a pane with `/cockpit`. The full reference is the mod's [README](../../mods/cockpit/README.md).

## Install

```bash
claude plugin install cockpit --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install cockpit --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure cockpit@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## Use it

Run `/cockpit`. The pane has these sections:

| Section | Shows | From |
|---|---|---|
| cost, context | session cost, context fill | the engine |
| git | branch and number of changed paths | `git status --porcelain -b` |
| pr checks | pass, fail and pending counts | `gh pr checks --json name,state` |
| your gauges | what you configure | MCP tool, command or HTTP URL |
| Inbox | messages other sessions sent you | `session.receive` |

The pr checks row is absent without `gh`, a PR or checks. Every row has a refresh button; `/cockpit` refreshes everything. Numeric gauges keep the last 40 values and draw a sparkline.

## Custom gauges

`gauges` is a JSON array. Each gauge is an `mcp`, `command` or `http` kind:

```json title="gauges setting"
[
  { "label": "Queue", "kind": "mcp", "server": "ops", "tool": "queue_depth", "args": { "queue": "main" }, "every": 30, "pick": "data.depth" },
  { "label": "Load", "kind": "command", "argv": ["uptime"], "every": 15, "pick": "/load averages?: ([\\d.]+)/" },
  { "label": "Health", "kind": "http", "url": "https://example.com/health.json", "every": 60, "pick": "status" }
]
```

- `every` is seconds (default 60, minimum 5). Each gauge has its own timer.
- `pick` is a dotted path into JSON or a `/regex/` (first capture group, else the match). Without it the first non-empty line is shown.
- A plain number (`42`, `12.5%`, `1,200`) is numeric and gets history. Anything else is text.
- A failing gauge keeps its last value and shows the error. Bad entries are skipped and listed in red at the foot of the pane.

## Inbox

Messages from other sessions are listed in the pane (the last 30) and raise a toast. With `quietInbox` on they are consumed: they do not reach the transcript or the model, so you must look at the pane. Your own prompts and messages inside a subagent are never touched.

## Away mode

When a turn ends with an answer and you have been idle longer than `awayMinutes`, a summary is sent. On macOS the idle time comes from `ioreg`. Elsewhere it is unknown, and an unknown idle time counts as present, so nothing is sent; set `presenceServer` and `presenceTool` to read idle seconds from an MCP tool. The summary is `answer` (the first 300 characters of the final answer) or `haiku` (one small model call per away turn). It goes out as a notification, or through an MCP tool if you set `awayServer` and `awayTool`. If that call fails, a notification is used.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `gauges` | `[]` | custom gauges, JSON |
| `refreshSeconds` | 30 | git and PR refresh period |
| `quietInbox` | off | consume inbox messages |
| `awayMode` | on | summary when you are away |
| `awayMinutes` | 5 | idle time that counts as away |
| `awaySummary` | `answer` | `answer` or `haiku` |
| `presenceServer`, `presenceTool`, `presenceArgs` | empty | presence from an MCP tool |
| `awayServer`, `awayTool`, `awayArgs` | empty | away message through an MCP tool |

`awayArgs` is a JSON object; every string containing `{{text}}` gets the summary. Empty means `{"text": "{{text}}"}`.

## Cost and limits

No model calls unless `awaySummary` is `haiku`. Timers run `git status` and `gh pr checks` every `refreshSeconds`, plus your gauges at their own rates.

> [!WARNING]
> `command` gauges run whatever argv you configure. Put only your own commands there.

Gauge history starts over with each session. The `ioreg` presence check is macOS only.
