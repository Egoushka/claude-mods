---
title: "thrift"
description: "Spend less on tokens: a model router, a context coach, a context forecast line, and /diet to drop system-prompt sections."
order: 15
section: "Guides"
---

thrift has four features, each on its own switch. The full reference is the mod's [README](../../mods/thrift/README.md).

## Install

```bash
claude plugin install thrift --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install thrift --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure thrift@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


The band above the prompt shows up to three lines:

```text
thrift · simple prompt: haiku would do (you're on opus); /model haiku to switch · diet saves ~2.1k per request
context 112k, growing ~6k per turn
context 163k is past 150k: [ Compact ] [ Dismiss ]
```

## Model router

On each prompt you type, one Haiku call sizes the work as `trivial`, `normal` or `hard`. Each tier maps to a model you choose.

| Setting | Default | Meaning |
|---|---|---|
| `routerMode` | `suggest` | `off`: no call. `suggest`: the band names the model that fits, only when it differs from yours. `auto`: the turn runs on that model |
| `trivialModel` | `haiku` | alias or full model id |
| `normalModel` | `sonnet` | alias or full model id |
| `hardModel` | `opus` | alias or full model id |

In `auto`, thrift rewrites `model` on each request of the main loop for that turn. Subagents keep their own model, and your `/model` choice is not changed.

> [!WARNING]
> The prompt cache is per model. A turn on a different model than the previous one reads the whole context uncached once. In a long session that can cost more than the cheaper model saves. `auto` suits short sessions; late in a big session, `suggest` and `/model` by hand is usually the better trade.

If the engine refuses an alias in `auto`, set a full model id in the tier setting (the mod's README says alias support is not documented).

## Context coach

After each response, the engine reports the context size. When it passes `coachThreshold` (default 150000 tokens; 0 turns the coach off), a toast fires once and the band shows a row with **Compact** and **Dismiss**. Compact uses the engine's own compaction and refuses while a turn runs. Dismiss hides the row until the context falls below the threshold and passes it again.

## Context line

One row with the context size and its growth per turn (a line fit through the last 6 turns, or `steady`). A fall of more than 30% (a compaction or `/clear`) starts the trend over. Controlled by `weather` (default on).

## Instruction diet

Run `/diet`. The pane lists the sections of the system prompt with an estimated size (characters divided by 4) and a **Drop** or **Restore** button each. Dropped sections are saved per working folder and removed from every request in that folder. The band shows the tokens saved per request.

`intro`, `system`, `tools`, `actions`, `lean_body` and `bare` are never droppable; the pane shows them as `pinned`. Dropping `doing_tasks` or `tone` changes how the model behaves, so try it on one project first. Controlled by `diet` (default on; off removes `/diet` and its effect).

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `routerMode` | `suggest` | `off`, `suggest` or `auto` |
| `trivialModel`, `normalModel`, `hardModel` | `haiku`, `sonnet`, `opus` | model per tier |
| `coachThreshold` | 150000 | tokens; 0 turns the coach off |
| `weather` | on | the context line |
| `diet` | on | `/diet` and its hook |

## Cost

| Feature | Model tokens |
|---|---|
| Router | one Haiku call per prompt, about 300 in and at most 8 out; runs before the turn |
| Coach, context line | none |
| Diet | none; it saves the sizes it shows, per request |

Where an organization manages Claude Code, `prompt.compose` hooks of a plugin you installed yourself do not run, so `/diet` lists sections but dropping has no effect.
