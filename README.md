<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/readme/banner-dark.svg">
  <img alt="claude-mods: Fifteen Claude Code mods you install one at a time: guardrails, a model router, a slop filter, memory recall, a live pane and more." src=".github/readme/banner-light.svg" width="100%">
</picture>

<p>
  <a href="https://github.com/Egoushka/claude-mods/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/Egoushka/claude-mods/actions/workflows/ci.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="Licence: MIT" src="https://img.shields.io/badge/licence-MIT-5f5a51"></a>
</p>

Fifteen Claude Code mods you install one at a time: guardrails, a model router, a slop filter, memory recall, a live pane and more.

<!-- readme:status:start -->
**Active**. I work on it this month.
<!-- readme:status:end -->

Most of what I want from Claude Code I used to write into `CLAUDE.md` and hope the model followed: don't force-push
without asking, don't print secrets, don't use Opus for a one-line question. A mod enforces it in the engine
instead. A mod is a Claude Code plugin whose hooks are one TypeScript module running inside the CLI: it can stop or
rewrite a tool call, edit what the model reads, draw a pane or a band above the prompt, call MCP servers and make its
own model requests.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/readme/demo-dark.svg">
  <img alt="Terminal recording: claude plugin test mods/guardrails: one real run from docs/demo.md" src=".github/readme/demo-light.svg">
</picture>

<sub>One real run, quoted from <a href="docs/demo.md">docs/demo.md</a>: guardrails installed into a fresh Claude Code 2.1.303 with no account signed in, the card is the test step: 18 tests pass.</sub>

## Quickstart

You need Node 22 and git; no Claude account, nothing calls a model. This installs Claude Code, adds this repo as a
plugin marketplace, installs one mod (guardrails) and runs its tests.

```sh
npm install -g @anthropic-ai/claude-code@2.1.303
git clone --depth 1 https://github.com/Egoushka/claude-mods && cd claude-mods
claude plugin marketplace add ./
claude plugin install guardrails@claude-mods
claude plugin list
claude plugin test mods/guardrails
```

### Use a mod in your own Claude Code

This part needs Claude Code 2.1.287 or newer, signed in. At the prompt of a terminal session:

```text
/plugin install guardrails --marketplace Egoushka/claude-mods
```

From a shell:

```text
claude plugin install guardrails --marketplace Egoushka/claude-mods
```

In the desktop app: click + next to the prompt box, then Plugins, Add marketplace with `Egoushka/claude-mods`, then
Add plugin. Swap `guardrails` for any mod below; settings show up in the config menu.

> [!WARNING]
> Read a mod before you install it. `claude plugin validate <folder>` lists every hook it registers and every call it makes.

## What it does

| Mod | What changes for you | Model calls |
|---|---|---|
| [guardrails](mods/guardrails) | Keeps work and personal tools apart, masks secrets in tool output, asks a second model before irreversible commands (force push, `rm -rf`, SQL drop), fixes common shell mistakes, stops retry loops, shows a diff budget | a fork per irreversible command; Haiku per prompt for the budget |
| [thrift](mods/thrift) | Tells you when a cheaper model would do, coaches and forecasts context use, `/diet` drops system-prompt sections you don't need | Haiku per prompt (router) |
| [tool-diet](mods/tool-diet) | Moves tools you never use behind ToolSearch so their schemas leave the prompt; invisible, you list the tools | none |
| [voice](mods/voice) | Strips filler and AI tells from replies; flags claims that cite no file:line, command output or URL | Haiku per long answer |
| [runstrip](mods/runstrip) | One row above the prompt while a chargehand run you started is going, with the cost so far; a toast when it ends | none |
| [recall](mods/recall) | Adds memories from your memory MCP server to each prompt, smarter @-mentions, turns repeated corrections into rules, `/verify` `/remember` `/why` on a selection | Haiku per prompt |
| [ratewatch](mods/ratewatch) | One toast when the 5-hour or weekly usage window passes 80%, naming the sessions that spent the most | none |
| [cockpit](mods/cockpit) | `/cockpit` pane with cost, context, git, PR checks and your own gauges; an inbox for messages from other sessions; a summary when you come back | optional Haiku summary |
| [cli-tools](mods/cli-tools) | Shell commands from your settings become typed tools the model sees from the first turn | none |
| [rival](mods/rival) | After a turn that changed files, a read-only reviewer looks for bugs in the diff and lists them above the prompt | one subagent review per changed turn |
| [forge](mods/forge) | Claude can propose a new mod; nothing is written until you approve it in a dialog | none |
| [ledger](mods/ledger) | Active hours per repo, `/hours`, CSV export, a monthly goal; drafts a post when a PR merges (never posts it) | one draft per merge, opt-in |
| [replay](mods/replay) | `/replay` steps through a session's file changes turn by turn | none |
| [switchboard](mods/switchboard) | One row above the prompt when another session has waited on you; `/board` lists every live session and its state | none |
| [redline](mods/redline) | One row above the prompt when your own health command or the branch's CI is red, with **Fix** (fills a prompt) and **Hide**; silent when green | none |

Every personal value (hosts, MCP server names, paths) is a setting that defaults to off. Each mod's README lists its
settings and what it costs.

## What it does not do

- It is not a sandbox. Mods run with your Claude Code session's access, so guardrails is a seatbelt against mistakes,
  not a security boundary.
- It does not post, send or merge anything for you: ledger drafts a post and never sends it, forge writes nothing
  until you approve it.
- It does not run outside Claude Code: every mod is a Claude Code plugin and needs the CLI or the desktop app.

First run: `claude plugin list` shows the mod and its version. A mod has nothing to diagnose on its own, so a bug report
needs that version, your OS and `claude --version`.

## How it works

```mermaid
flowchart LR
  you[Your prompt] --> ps[prompt.submit<br/>recall · thrift · guardrails]
  ps --> model[Claude]
  td[tool.describe<br/>tool-diet] --> model
  model --> tc[tool.call<br/>guardrails · cli-tools · forge · replay · runstrip]
  tc --> tool[Shell, Edit, MCP tools]
  tool --> sa[session.append<br/>guardrails masks secrets · voice cleans replies]
  sa --> model
  model --> tcomp[turn.complete<br/>rival · ledger · cockpit · switchboard]
  tcomp --> ui[ui.render<br/>band above the prompt: redline · runstrip · switchboard · panes]
```

Each mod is a folder under `mods/` listed in [.claude-plugin/marketplace.json](.claude-plugin/marketplace.json). Its
`hooks/register.tsx` subscribes to engine events (the boxes in the diagram) and either passes the event on, changes
it or refuses it. The band above the prompt is one shared surface: every mod adds its row to what the others drew and
never replaces it, so any set of mods can run together. `scripts/check.sh` type-checks, validates and tests every mod.

| | Value | Source |
|---|---|---|
| Mods | 15 | `.claude-plugin/marketplace.json` |
| Test cases | 234 in 16 files | `grep -cE '^\s*(test\|it)\('` over `mods/*/tests/*.test.ts`, 2026-12-08 |

## Docs

- [Guide](https://hrabovskyi.online/projects/claude-mods/docs/) (also in [docs/guide](docs/guide))
- Each mod's README (linked in the table): what it does, its settings, what it costs
- [CONTRIBUTING.md](CONTRIBUTING.md): how a mod is laid out and the rules learned writing these

## Help and feedback

- **Something broke or surprised you:** [open an issue](https://github.com/Egoushka/claude-mods/issues/new/choose).
  Say which mod, `claude --version`, and paste the output of `claude plugin validate mods/<mod>`.
- **A security problem:** follow the security policy linked from the issue page, not a public issue.
- **Contributing:** [CONTRIBUTING.md](CONTRIBUTING.md).

<!-- readme:footer:start -->
---

<sub>Made by [Yehor Hrabovskyi](https://hrabovskyi.online) · [MIT licence](LICENSE).</sub>
<!-- readme:footer:end -->
