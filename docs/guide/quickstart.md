---
title: "Quickstart"
description: "Install one claude-mods mod, replay, add its marketplace, and see its pane open in Claude Code."
order: 2
section: "Get started"
---

You add the marketplace, install one mod (replay, which needs no settings), and open its pane.

## Requirements

Claude Code 2.1.287 or newer (the repository README's stated minimum; CI validates against 2.1.303). Check yours:

```bash
claude --version
```

## Install a mod

From a shell, install replay straight from the marketplace. The first install adds the marketplace for you:

```bash
claude plugin install replay --marketplace Egoushka/claude-mods
```

You see the marketplace added, then `Successfully installed plugin: replay@claude-mods`. It also prints a note that some options are not yet set. replay's options are optional, so you can ignore it.

At the prompt of a terminal session the same is:

```text
/plugin install replay --marketplace Egoushka/claude-mods
```

In the desktop app, click + next to the prompt box, choose Plugins, then Add marketplace with `Egoushka/claude-mods`, then Add plugin.

Swap `replay` for any mod in the [overview](index.md#what-it-is).

## Run it once

1. Start a new Claude Code session, or run `/reload-plugins` in the open one.
2. Ask Claude to create or edit a file.
3. Run `/replay`.

## How you know it worked

- `claude plugin list` shows `replay@claude-mods` with `Status: enabled`.
- `/replay` opens a pane headed `◀ turn N (k of m) ▶`, with the file name, `+added −removed` counts and its diff.

If `/replay` is not a known command, see [Troubleshooting](troubleshooting.md#a-slash-command-is-not-found).

## Change a setting

Most mods have settings. Show them for replay, then save one:

```bash
claude plugin configure replay@claude-mods
echo '{"maxChanges":"50"}' | claude plugin configure replay@claude-mods --values-stdin
```

The second command prints `Configuration saved. Restart Claude Code to apply it.` More in [Configuration](configuration.md#set-an-option).

## Remove it

```bash
claude plugin uninstall replay@claude-mods
```
