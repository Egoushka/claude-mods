---
title: "forge"
description: "Let Claude propose a new mod and write it only after you approve it in a dialog."
order: 5
section: "Guides"
---

forge registers a tool named `forge` that Claude calls with `{ name, purpose, files }` to propose a mod. Nothing is written until you press Approve. The full reference is the mod's [README](../../mods/forge/README.md).

> [!CAUTION]
> Mods are not sandboxed. A mod's hooks run inside Claude Code with the same reach as the CLI: files, processes, the network and your tool calls. Read every file in the dialog before you press Approve. Forge never installs or enables what it writes.

## Install

```bash
claude plugin install forge --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install forge --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure forge@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## Approve a proposal

1. Ask Claude to build a mod. It calls `forge`.
2. forge checks the proposal. The name is `a-z0-9-` (40 characters at most); paths are relative with no `..`, `.git`, `.env*` or `node_modules`; only `.ts`, `.tsx`, `.json` and `.md` files; at most 24 files, 120,000 characters each, 400,000 in all; every `.json` parses; `.claude-plugin/plugin.json` exists with the same name. A failed check goes back to Claude as an error and no dialog opens.
3. A dialog shows the purpose, the target folder and each file, with **Approve** (`a`) and **Reject** (`r`). Escape closes it without deciding; `/forge-show` reopens it.
4. On Approve the files are written under `forgeDir`, then `claude plugin validate <dir>` runs. The verdict goes to Claude with the line that loads the mod: `claude --plugin-dir <dir>`, or `CLAUDE_CODE_PLUGIN_DIRS=<dir>`. An existing folder is never overwritten.

You know it worked when the folder exists under `forgeDir` and Claude reports "Approved" with the number of files written.

## When you answer late

The call waits `approvalWaitSeconds` for your press. If you are slower it returns **PENDING**, and Claude stops and asks you to answer the dialog. The dialog stays open. When you press Approve or Reject later, or run `/forge-approve` or `/forge-reject`, you get a toast and Claude gets a hidden message on its next turn. One proposal is open at a time.

## Repeated sequences

forge watches Bash and MCP calls the model makes. A sequence of 2 to 8 different calls that has run 3 times without overlap shows a row above the prompt, such as `forge: Claude ran git status → npm run build 3 times. Bundle it into one tool?`. **Draft a tool** asks Claude to judge whether it is worth automating and, if so, to propose it through `forge`. Each sequence is offered once.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `forgeDir` | `~/.claude/forged-mods/<name>/` | where approved mods go |
| `suggestRepeats` | on | offer a mod when a sequence repeats |
| `approvalWaitSeconds` | 7 | how long the call holds for your answer; 0 always returns PENDING |

## Cost and limits

No model calls of its own. The tool's schema sits in every request (about 400 tokens), and each proposal costs the tokens Claude spends writing the files.

- Validation checks the shape of a proposal, not what the code does. A valid mod can still do harm.
- A write that fails halfway leaves a partial folder. Remove it yourself.
- A second proposal under an approved name does not change that mod. Use a new name.
