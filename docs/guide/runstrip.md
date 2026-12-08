---
title: "runstrip"
description: "Show a row above the prompt while a chargehand run you started is going, with its cost so far and a toast when it ends."
order: 13
section: "Guides"
---

runstrip lists the chargehand runs this session started and has not seen finish. It does nothing until you name a chargehand MCP server in `servers`. The full reference is the mod's [README](../../mods/runstrip/README.md).

## Install

```bash
claude plugin install runstrip --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install runstrip --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure runstrip@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## What you see

While a run is going, one line above the prompt:

```text
Chargehand: 2 running: run_8f3a… 4m verify $3.10, run_c41d… 1m
```

Each run shows a short id, how long it has been going, its stage when the server reports one, and the batch cost so far when the server prices the run. A run without a price shows no cost. When a run ends, the row drops it and a toast says how: `Chargehand run run_8f3a… completed, $3.10.` A run the server lost reads `was lost: the server stopped before it finished`.

You know it worked when starting a run from this session through `orchestrate` on the named server makes the row appear.

## How it knows

When this session calls `orchestrate` on a server named in `servers` and the answer is a `run-status/v1` that says `queued` or `running`, the run id is kept. Every `everySeconds` the mod asks the same server's `result` tool for each unfinished run. A failed read keeps the run; a run that never answers is dropped after six hours. Runs started by other sessions are not shown here; see [switchboard](switchboard.md). The mod reads only; it never starts, stops or changes a run.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `servers` | empty (off) | chargehand MCP server names as `/mcp` lists them, comma separated |
| `everySeconds` | 15 | how often each unfinished run is read; at least 5 |

## Cost

No model calls. One MCP `result` call per unfinished run per interval, on a server you named.
