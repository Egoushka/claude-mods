---
title: "Configuration"
description: "How to set a mod's options, every setting of every mod with its default, every slash command, and which mods make model calls."
order: 19
section: "Reference"
---

Settings are the plugin's `userConfig`, declared in each mod's `.claude-plugin/plugin.json`. Every mod page has a Settings table with the meaning of each key. This page lists them all.

## Set an option

Show a mod's options and which are unset:

```bash
claude plugin configure replay@claude-mods
```

Save values by piping a JSON object of single-line strings. Options you leave out keep their values:

```bash
echo '{"maxChanges":"50"}' | claude plugin configure replay@claude-mods --values-stdin
```

You can also pass `--config KEY=VALUE` (repeatable) to `claude plugin install`, or run `/plugin configure replay@claude-mods` inside Claude Code. Restart Claude Code to apply a change. A setting whose title ends in "(JSON)" takes JSON text.

Every personal value defaults to empty or off, so a fresh install does nothing personal.

## Slash commands

| Command | Mod | Does |
|---|---|---|
| `/cli-tools` | cli-tools | list registered tools and problems in the setting |
| `/cockpit` | cockpit | open the live pane |
| `/forge-show`, `/forge-approve`, `/forge-reject` | forge | reopen, approve or reject the open proposal |
| `/hours` | ledger | active hours per repo, CSV export |
| `/friction` | recall | open the friction log |
| `/verify`, `/why`, `/remember` | recall | act on the mouse selection |
| `/replay` | replay | step through file changes |
| `/board` | switchboard | list live sessions |
| `/diet` | thrift | drop or restore system-prompt sections |

## What costs model calls

| Mod | Call | Switch off |
|---|---|---|
| guardrails | a fork per irreversible command; Haiku per prompt for the diff budget | `secondOpinion`; `diffBudget` to a number or -1 |
| thrift | Haiku per prompt (router) | `routerMode` to `off` |
| voice | one call per long answer (auditor) | `audit` |
| recall | Haiku per prompt (harvester); an MCP call per prompt (memory) | `harvestCorrections`; empty `memoryServer` |
| cockpit | one call per away turn, only when `awaySummary` is `haiku` | `awaySummary` to `answer` |
| rival | one subagent run per qualifying turn | `enabled`, or a higher `minLines` |
| ledger | one call per merged pull request in `publicRepos` | empty `publicRepos` or `draftsDir` |

The other mods make none: tool-diet, runstrip, ratewatch, cli-tools, forge, replay, switchboard and redline.

## Every setting

Each table gives the key, its type, its default, and its title in the settings menu.

### cli-tools

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `tools` | string | `[]` | Tools (JSON) |
| `maxOutputChars` | number | `20000` | Output cap (characters) |

### cockpit

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `gauges` | string | `[]` | Custom gauges (JSON) |
| `refreshSeconds` | number | `30` | Built-in refresh (seconds) |
| `quietInbox` | boolean | off | Quiet inbox |
| `awayMode` | boolean | on | Away mode |
| `awayMinutes` | number | `5` | Away after (minutes idle) |
| `awaySummary` | string | `answer` | Away summary (answer, haiku) |
| `presenceServer` | string | empty | Presence MCP server |
| `presenceTool` | string | empty | Presence MCP tool |
| `presenceArgs` | string | `{}` | Presence tool arguments (JSON) |
| `awayServer` | string | empty | Away MCP server |
| `awayTool` | string | empty | Away MCP tool |
| `awayArgs` | string | empty | Away tool arguments (JSON) |

### forge

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `forgeDir` | string | `~/.claude/forged-mods/<name>/` | Where forged mods go |
| `suggestRepeats` | boolean | on | Suggest a mod for repeated work |
| `approvalWaitSeconds` | number | `7` | Seconds the tool call waits for you |

### guardrails

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `boundaryPaths` | string | empty | Boundary paths |
| `fencedTools` | string | empty | Tools blocked inside the boundary |
| `fencedHosts` | string | empty | Hosts blocked inside the boundary |
| `insideOnlyTools` | string | empty | Tools allowed only inside the boundary |
| `maskSecrets` | boolean | on | Mask secrets |
| `secondOpinion` | boolean | on | Second opinion |
| `shellFixes` | boolean | on | Shell autocorrect |
| `loopBreaker` | boolean | on | Loop breaker |
| `diffBudget` | number | `0` | Diff budget |

### ledger

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `idleMinutes` | number | `10` | Idle minutes |
| `csvPath` | string | empty | CSV export path |
| `hourlyRate` | number | `0` | Hourly rate |
| `currency` | string | `USD` | Currency |
| `monthlyGoal` | number | `0` | Monthly goal |
| `publicRepos` | string | empty | Public repos |
| `draftsDir` | string | empty | Drafts folder |
| `draftModel` | string | `haiku` | Draft model |

### ratewatch

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `percent` | number | `80` | Warn at (percent) |
| `share` | boolean | on | Name the sessions that spent the most |
| `dir` | string | empty | Shared folder |

### recall

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `memoryServer` | string | empty | Memory server |
| `recallTool` | string | `recall` | Recall tool |
| `recallArgs` | string | `{"query": "{{query}}"}` | Recall arguments |
| `maxChars` | number | `2000` | Memory size cap |
| `minWords` | number | `6` | Minimum words for recall |
| `smartMentions` | boolean | on | Smart @-mentions |
| `harvestCorrections` | boolean | on | Correction harvester |
| `showMemoryRow` | boolean | off | Memory row above the prompt |
| `instructionsFile` | string | `CLAUDE.md` | Instructions file |
| `frictionFile` | string | empty | Friction file |
| `retainServer` | string | empty | Retain server |
| `retainTool` | string | `retain` | Retain tool |
| `retainArgs` | string | `{"content": "{{text}}"}` | Retain arguments |

### redline

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `watchCi` | boolean | on | Watch this branch's PR checks |
| `healthCommand` | string | empty | Health command (JSON argv) |
| `healthOkPattern` | string | empty | Health OK pattern (regex) |
| `healthLabel` | string | `Health` | Health label |
| `everySeconds` | number | `120` | Check every (seconds) |

### replay

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `maxChanges` | number | `100` | Changes kept |
| `maxDiffChars` | number | `12000` | Characters per diff |

### rival

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `enabled` | boolean | on | Review after turns |
| `model` | string | `sonnet` | Reviewer model |
| `minLines` | number | `20` | Smallest diff |
| `minConfidence` | number | `50` | Lowest confidence shown |
| `cooldownMinutes` | number | `10` | Cooldown |

### runstrip

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `servers` | string | empty | Chargehand MCP servers |
| `everySeconds` | number | `15` | Check every (seconds) |

### switchboard

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `dir` | string | empty | Shared folder |
| `showBand` | boolean | on | Row above the prompt |
| `minWaitSeconds` | number | `30` | Wait before the row appears (seconds) |

### thrift

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `routerMode` | string | `suggest` | Model router (off, suggest, auto) |
| `trivialModel` | string | `haiku` | Model for trivial prompts |
| `normalModel` | string | `sonnet` | Model for normal prompts |
| `hardModel` | string | `opus` | Model for hard prompts |
| `coachThreshold` | number | `150000` | Context coach threshold (tokens) |
| `weather` | boolean | on | Context forecast |
| `diet` | boolean | on | Instruction diet |

### tool-diet

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `tools` | string | empty | Tools to move behind ToolSearch |

### voice

| Setting | Type | Default | Meaning |
|---|---|---|---|
| `slopFilter` | boolean | on | Slop filter |
| `mode` | string | `rewrite` | Filter mode (rewrite, flag) |
| `extraPhrases` | string | empty | Extra banned phrases |
| `audit` | boolean | on | Evidence auditor |
| `auditModel` | string | `haiku` | Auditor model |
| `auditMinLength` | number | `600` | Audit minimum length |
