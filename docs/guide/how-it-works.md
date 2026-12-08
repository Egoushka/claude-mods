---
title: "How mods work"
description: "What a mod is, which engine events they hook, how they share the row above the prompt, and why they are not a sandbox."
order: 18
section: "Concepts"
---

This page explains the words the mod pages use. The rules for writing a mod are in [CONTRIBUTING.md](../../CONTRIBUTING.md).

## A mod

A mod is a Claude Code plugin. Its `hooks/hooks.json` names one module, `hooks/register.tsx`, which exports `register(on, options)`. The module subscribes to engine events with `on(...)`. Each handler passes the event on, changes it, or refuses it. Settings come from the plugin's `userConfig` in `.claude-plugin/plugin.json`, and arrive in `options`.

## Events the mods use

| Event | When | Used by |
|---|---|---|
| `session.start` | a session begins | guardrails, rival |
| `prompt.submit` | you send a prompt | recall, thrift, guardrails |
| `tool.describe`, `tool.list` | the tool list is built | tool-diet, guardrails |
| `tool.call` | the model calls a tool | guardrails, cli-tools, forge, replay, runstrip |
| `session.append` | a row is added to the transcript | guardrails (masks secrets), voice (cleans replies) |
| `turn.complete` | a turn ends | rival, ledger, cockpit, switchboard |
| `ui.render` | the band above the prompt is drawn | redline, runstrip, switchboard, panes |
| `command.run` | you run a slash command | the commands in [Configuration](configuration.md#slash-commands) |

The first column is the engine's own name for the event; the mapping comes from the diagram in the repository README.

## The band above the prompt

The band is one surface shared by every mod. Each mod adds its row to what the others drew and never replaces it, so any set of mods can run together. Rows stay out of the way while a survey is shown above the prompt.

## Shared folders

ratewatch and switchboard let sessions see each other through small JSON files in a shared folder (`~/.claude/ratewatch`, `~/.claude/switchboard`). The files hold ids, names, state, cost and times. They never hold prompts, paths or tool output, and nothing is sent anywhere.

## Not a sandbox

Mods run with your Claude Code session's access: files, processes, the network and your tool calls. A mod that is installed can do what the CLI can do. guardrails reduces mistakes; it does not contain a hostile mod. Read a mod before you install it, and use `claude plugin validate <folder>` to list its hooks.

## Where the spend goes

Several mods make model calls of their own. [Configuration](configuration.md#what-costs-model-calls) lists which, and how to switch each off.
