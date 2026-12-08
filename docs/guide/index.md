---
title: "claude-mods"
description: "Fifteen Claude Code mods you install one at a time: guardrails, a model router, a slop filter, memory recall, a live pane and more."
order: 1
section: "Get started"
---

claude-mods is a plugin marketplace of mods for Claude Code. A mod is a Claude Code plugin whose hooks are one TypeScript module running inside the CLI. It can stop or rewrite a tool call, edit what the model reads, draw a pane or a row above the prompt, call MCP servers and make its own model requests.

## What it is

Each mod is a folder under [mods/](../../mods), listed in [.claude-plugin/marketplace.json](../../.claude-plugin/marketplace.json), and installs on its own. You install only the ones you want. Most of what the mods do you could write into `CLAUDE.md` and hope the model follows. A mod enforces it in the engine instead.

The marketplace lists 15 mods. The repository's README says sixteen; the marketplace file and the `mods/` folder hold fifteen, and these docs cover those fifteen.

| Mod | What changes for you | Model calls |
|---|---|---|
| [guardrails](guardrails.md) | work and personal boundary, secret masking, a second opinion before irreversible commands | a fork per irreversible command; Haiku per prompt for the diff budget |
| [thrift](thrift.md) | model router, context coach, `/diet` | Haiku per prompt (router) |
| [tool-diet](tool-diet.md) | moves unused tools behind ToolSearch | none |
| [voice](voice.md) | strips filler and AI tells; flags claims with no source | Haiku per long answer |
| [runstrip](runstrip.md) | a row while a chargehand run you started is going | none |
| [recall](recall.md) | memory recall, @-mention context, correction rules | Haiku per prompt |
| [ratewatch](ratewatch.md) | one toast when a usage window passes 80% | none |
| [cockpit](cockpit.md) | `/cockpit` pane: cost, context, git, PR checks, gauges, inbox | optional Haiku summary |
| [cli-tools](cli-tools.md) | shell commands become typed tools | none |
| [rival](rival.md) | a read-only reviewer looks for bugs in your diff | one subagent run per changed turn |
| [forge](forge.md) | Claude proposes a mod; you approve it in a dialog | none |
| [ledger](ledger.md) | active hours per repo, `/hours`, post drafts | one draft per merge, opt-in |
| [replay](replay.md) | `/replay` steps through file changes | none |
| [switchboard](switchboard.md) | a row when another session waits on you; `/board` | none |
| [redline](redline.md) | a row when your health command or CI is red | none |

## Who it is for

You use Claude Code in the terminal or the desktop app and want to change how it behaves: guard it, cheapen it, or add a pane. You can read TypeScript if you want to check a mod before you trust it.

## What it is not

- It is not a sandbox. Mods run with your Claude Code session's access. guardrails is a seatbelt against mistakes, not a security boundary.
- It is not one product. There is no "install everything" step, and no mod needs another.
- It does not ship an author's infrastructure. Every personal value (hosts, MCP server names, paths) is a setting that defaults to off.

> [!WARNING]
> Read a mod before you install it. `claude plugin validate <folder>` lists every hook it registers and every call it makes.

## Where it stands

Mod versions run from 0.1.0 to 0.1.4 (`.claude-plugin/plugin.json` in each mod). The repository's CI validates and tests every mod against a pinned Claude Code release (`.github/workflows/ci.yml`). Not every mod has been looked at on screen in every surface: the redline, runstrip and switchboard READMEs say the Desktop app has not been checked.

## Where to go next

- [Quickstart](quickstart.md): install one mod and see it work.
- One page per mod, listed above.
- [How mods work](how-it-works.md)
- [Configuration](configuration.md): how to set an option, every setting and every slash command.
- [Troubleshooting](troubleshooting.md)

## Report a problem

Open an issue at [github.com/Egoushka/claude-mods/issues/new/choose](https://github.com/Egoushka/claude-mods/issues/new/choose). Include:

- the mod and its version (`claude plugin list`);
- your Claude Code version (`claude --version`) and operating system;
- whether you use the terminal, the desktop app or an editor;
- what you did, what you expected, and the output or screenshot.
