---
title: "guardrails"
description: "Rules you would otherwise put in CLAUDE.md, enforced by the engine: a work and personal boundary, secret masking, and command checks."
order: 6
section: "Guides"
---

guardrails enforces what you would otherwise write in CLAUDE.md and hope the model follows. The full reference is the mod's [README](../../mods/guardrails/README.md).

> [!NOTE]
> guardrails is a seatbelt against mistakes, not a sandbox. Regex rules are best effort, and a command built to dodge them will.

## Install

```bash
claude plugin install guardrails --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install guardrails --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure guardrails@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## What it does

| Feature | Behaviour |
|---|---|
| Boundary | A session in a folder matching `boundaryPaths` cannot call `fencedTools` or reach `fencedHosts`. Sessions outside it cannot call `insideOnlyTools`. Judged on every call. |
| Secret masking | Keys, tokens, private keys, JWTs, connection-string passwords and `*_TOKEN=` assignments in tool output become `[masked:<kind>]`. `${TOKEN}` placeholders are left alone. |
| Second opinion | Before a force push, hard reset, `git clean -f`, branch delete, `rm -rf`, SQL drop, truncate or unbounded delete, EF migration, container wipe or repo delete, a forked model call answers ALLOW or DENY. DENY stops the command. Each approved command is asked once per session. |
| Shell autocorrect | `cd dir && gh pr …` becomes `gh pr … -R owner/repo`; `gh … \| jq` is stopped with the `--json --jq` alternative; `timeout N` is dropped; `echo ===` is quoted for zsh. |
| Loop breaker | The fourth identical failing shell command is stopped, and so is the third Edit that flips a file back to a previous version. |
| Diff budget | The status line shows changed lines against `HEAD` only once over budget. |

The status line shows only what needs a look, such as `guard: inside boundary · 1 stopped · diff +120 −30, over 100`.

## Set up the boundary

Boundary settings are regular expressions. The boundary is off while `boundaryPaths` is empty.

```text title="Example values"
boundaryPaths    /work(/|$)
fencedTools      ^mcp__(personal-notes|home)__
fencedHosts      my-home\.example
insideOnlyTools  ^mcp__work-
```

A session whose folder matches `boundaryPaths` is inside. A session that starts elsewhere is fenced from the first built-in tool call that names a path under `boundaryPaths`. Relative paths are resolved against the session folder, and in a shell command against each `cd`, `pushd` or `-C` before them. A fence with no known folder fails closed. Fenced tools are also dropped from the model's tool list.

You know it worked when a fenced tool call is refused with a message that begins `guardrails:`.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `boundaryPaths` | empty (off) | regex over the session folder and paths named by built-in tools |
| `fencedTools` | empty | regex over tool names blocked inside |
| `fencedHosts` | empty | regex over URLs and commands blocked inside |
| `insideOnlyTools` | empty | regex over tools callable only inside |
| `maskSecrets` | on | secret masking |
| `secondOpinion` | on | the second opinion |
| `shellFixes` | on | shell autocorrect |
| `loopBreaker` | on | the loop breaker |
| `diffBudget` | 0 | lines; 0 sizes it per task with Haiku, -1 turns it off |

## Cost

The second opinion is one forked request per distinct irreversible command, and it reuses the session's prompt cache. The diff budget is one Haiku classification per typed prompt; set `diffBudget` to a number or -1 to skip it. Everything else is local.

## Limits

- `~`, `$HOME` and other variables are matched as written, not expanded.
- Quoting tricks (`wo""rk`), symlinks and `cd -` are beyond a static check. `cd -` and a bare `cd` fence the session to be safe.
- A session that starts elsewhere and never names a path under the boundary is outside it.
- Hiding fenced tools from the tool list needs Claude Code 2.1.325 or later. Older builds ignore the `tool.list` hook, and only the call guard applies.
- A session that enters the boundary mid-turn can still see a personal tool until the call guard refuses it.
- A known unexplained case is tracked in [issue 21](https://github.com/Egoushka/claude-mods/issues/21): a Desktop session leaked MCP calls from inside the boundary folder.
- [scripts/probe-fence.sh](../../scripts/probe-fence.sh) probes whether the boundary denies a call on your build.
