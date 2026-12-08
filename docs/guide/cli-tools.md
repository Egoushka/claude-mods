---
title: "cli-tools"
description: "Turn shell commands from your settings into typed tools the model can call from the first turn."
order: 3
section: "Guides"
---

cli-tools registers each shell command you list as a tool named `mcp__cli-tools__<name>`, with its schema in the prompt from the first turn. The full reference is the mod's [README](../../mods/cli-tools/README.md).

## Install

```bash
claude plugin install cli-tools --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install cli-tools --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure cli-tools@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## Define a tool

Set `tools` to a JSON array. Each entry has a `name` (1 to 64 letters, digits, `_` and `-`), a `description` the model reads, an `argv` array where `{{param}}` is replaced by the call's value, a `params` object, and an optional `timeoutMs`.

```json title="tools setting"
[
  {
    "name": "disk_free",
    "description": "Free disk space on the machine",
    "argv": ["df", "-h"],
    "params": {}
  }
]
```

A parameter is `{ type, description, required?, enum?, allowDash? }`. `type` is `string`, `number`, `integer` or `boolean`; `required` defaults to true. `timeoutMs` defaults to 30000 and is at most 600000.

## Use it

Restart Claude Code, then run `/cli-tools`. It lists what is registered and any problems found in the setting. Bad entries are skipped; the rest load. Ask Claude to check the disk space: it calls `mcp__cli-tools__disk_free` and gets `exit code: N`, then `stdout:` and `stderr:`.

## How a call runs

1. The input is checked against `params`. A problem comes back to the model as an error, and nothing runs.
2. `argv` is built. The command is never run through a shell, so `;` or `$(...)` in a value is plain text. An argument that uses an optional parameter the call left out is dropped whole.
3. A string value that fills a whole argument and starts with `-` is refused. Set `"allowDash": true` on that parameter to allow it.
4. The command runs in the session's working directory with `timeoutMs`.
5. The output is cut to `maxOutputChars`. A non-zero exit or a timeout is marked as an error.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `tools` | `[]` | the JSON array above |
| `maxOutputChars` | 20000 | each of stdout and stderr is cut to this |

## Cost and limits

No model calls. Each tool's schema sits in the prompt every turn.

> [!WARNING]
> There is no permission prompt per call. The commands you list are the grant: list only commands you are happy for the model to run with any allowed value.

- Tools register when the session starts. A removed tool stops being served at once but may stay listed until the session restarts.
- Output is read whole. Streaming commands such as `tail -f` do not fit. The engine keeps the first 4 MiB of each stream.
