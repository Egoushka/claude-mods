---
title: "Troubleshooting"
description: "Fix a mod that does nothing, a slash command that is not found, a blocked tool call, a missing row, and cost you did not expect."
order: 20
section: "Reference"
---

Start with two commands. They show what is installed and whether a mod loads:

```bash
claude plugin list
claude plugin validate mods/<name>
```

`claude plugin list` shows each plugin's version and status. `claude plugin validate <folder>` (run it on a clone of this repository) lists the mod's hooks and reports errors. A warning that the plugin directory's own checks are not applied is expected for these mods. The command still ends with "Validation passed with warnings".

## A mod does nothing after I install it

Most mods are off until you give them a value. These do nothing with the default settings:

| Mod | Needs |
|---|---|
| guardrails boundary | `boundaryPaths`, plus `fencedTools`, `fencedHosts` or `insideOnlyTools` |
| recall memory | `memoryServer` |
| runstrip | `servers` |
| tool-diet | `tools` |
| cli-tools | `tools` |
| ledger post drafts | `publicRepos` and `draftsDir` |
| redline health line | `healthCommand` (the CI part works with `gh` signed in) |

Restart Claude Code after you change a setting, or run `/reload-plugins`. A mod that only draws a row, such as switchboard, redline and runstrip, shows nothing when there is nothing to report. That is its normal state.

## A slash command is not found

Start a new session or run `/reload-plugins` after installing. Check that the mod is enabled in `claude plugin list`. Each mod's page lists the commands it adds; for example `/replay` comes from replay and `/board` from switchboard.

## Claude Code is older than the mod expects

The repository README states a minimum of Claude Code 2.1.287. guardrails hides fenced tools from the tool list only on 2.1.325 or later. Check `claude --version`. What an older build prints when it cannot load a mod is not verified.

## The install says some options are not yet set

`claude plugin install` prints a count of userConfig options "not yet set". For most mods the options are optional and the mod works with its defaults. See [Configuration](configuration.md).

## A tool call is refused with "guardrails:"

guardrails stopped it on purpose. The messages begin with `guardrails:`. The ones in the source:

- `this exact command failed 3 times in a row. Stop retrying it: read the error, change the approach, or ask the person.`
- `gh works here only as a standalone call: drop the cd … && and pass -R owner/repo.`

To stop a feature, turn off its setting: `loopBreaker`, `shellFixes`, `secondOpinion`, or clear `boundaryPaths`. See [guardrails](guardrails.md). A known open problem with the boundary on Desktop is tracked in [issue 21](https://github.com/Egoushka/claude-mods/issues/21).

## A secret shows up as [masked:...]

That is secret masking in guardrails. Set `maskSecrets` to off to stop it.

## A cli-tools tool returns an error

The error says what is wrong with the call:

- `unknown parameter "<key>"; expected <names>`
- `missing required parameter "<key>"`
- `parameter "<key>" must be a string`
- `parameter "<key>" cannot start with "-" (it would be read as an option)`

Run `/cli-tools` to see problems in the `tools` setting.

## forge returns PENDING

You did not answer the dialog within `approvalWaitSeconds` (default 7). Press Approve or Reject, or run `/forge-approve`, `/forge-reject` or `/forge-show`. See [forge](forge.md).

## A cockpit gauge is red or missing

Entries that are not valid are listed in red at the foot of the pane. The pr checks row is absent without `gh`, a pull request or checks. Presence is read with `ioreg`, which exists on macOS only.

## recall adds nothing

recall does nothing while `memoryServer` is empty.

## /verify, /why or /remember say nothing is selected

They read the mouse selection, which is available only in the fullscreen terminal and in the desktop app.

## /diet has no effect

Under an organization-managed Claude Code, `/diet` has no effect.

## rival costs more than I expected

rival runs a model call on qualifying turns. Raise `minLines` or `cooldownMinutes`, choose a cheaper `model`, or set `enabled` to off. See [rival](rival.md).

## ratewatch never shows anything

Off a subscription there are no usage windows, so nothing appears.

## switchboard does not see my other sessions

Sessions see each other only when they use the same `dir`.

## tool-diet has no effect

It does nothing while `tools` is empty. After a change run `/reload-plugins` or start a new session.

## Report a problem

Open an issue at [github.com/Egoushka/claude-mods/issues/new/choose](https://github.com/Egoushka/claude-mods/issues/new/choose). Include:

- the mod and its version (`claude plugin list`);
- your Claude Code version (`claude --version`) and operating system;
- whether you use the terminal, the desktop app or an editor;
- what you did, what you expected, and the output or screenshot.
