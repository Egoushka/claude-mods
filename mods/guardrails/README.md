# guardrails

Rules you'd otherwise write in CLAUDE.md and hope the model follows, enforced by the engine.

```
/plugin install guardrails --marketplace Egoushka/claude-mods
```

| Feature | What it does | Hooks |
|---|---|---|
| Boundary | A session whose folder matches `boundaryPaths` cannot call `fencedTools` or reach `fencedHosts` (WebFetch URLs, shell commands). Sessions outside it cannot call `insideOnlyTools`. Use it to keep employer code away from personal services, or the reverse. The folder is judged on every call, not only at session start: a session that began elsewhere is fenced from the first built-in tool call that names a path under `boundaryPaths` (Read, Edit, Bash, …). Relative paths count: they are resolved against the session folder, and in a shell command against each `cd`, `pushd` or `-C` before them. A fence with no known folder fails closed. Fenced tools are also dropped from the model's tool list (inside), and `insideOnlyTools` outside, so the model is not offered what it would be refused. | `session.start`, `tool.call`, `tool.list` |
| Secret masking | Keys, tokens, private keys, JWTs, connection-string passwords and `*_TOKEN=`-style assignments in tool output become `[masked:<kind>]` before the model reads them. Placeholders like `${TOKEN}` are left alone. | `session.append` (door `tool-result`) |
| Second opinion | Before a force push, hard reset, `git clean -f`, branch delete, `rm -rf`, SQL drop/truncate/unbounded delete, EF migration, container wipe or repo delete, a forked model call reads the conversation and answers ALLOW or DENY. DENY stops the command and tells Claude to get explicit confirmation. Each approved command is asked once per session. | `tool.call`, `$.model.fork` |
| Shell autocorrect | `cd dir && gh pr …` becomes `gh pr … -R owner/repo`; `gh … \| jq` is stopped with the `--json --jq` alternative; `timeout N` is dropped (macOS has none); `echo ===` gets quoted for zsh. Claude is told what changed. | `tool.call` |
| Loop breaker | The fourth identical failing shell command is stopped, and so is the third Edit that flips a file back to a previous version. | `tool.call` |
| Diff budget | After each edit, lines changed against `HEAD` are tracked; the status line shows them only once over budget, with one toast asks for a smaller change. The budget is sized per task by Haiku unless you fix one. | `prompt.submit`, `tool.call` |

The status line shows only what needs a look, like `guard: inside boundary · 1 stopped · diff +120 −30, over 100`. Masking and corrections happen silently.

## Settings

| Field | Default | Meaning |
|---|---|---|
| `boundaryPaths` | empty (off) | Regex over the session folder, and over paths named by built-in tool calls, that marks a fenced session, e.g. `/work(/\|$)` |
| `fencedTools` | empty | Regex over tool names blocked inside, e.g. `^mcp__(personal-notes\|home)__` |
| `fencedHosts` | empty | Regex over URLs/commands blocked inside, e.g. `my-home\.example` |
| `insideOnlyTools` | empty | Regex over tools callable only inside |
| `maskSecrets` | true | |
| `secondOpinion` | true | |
| `shellFixes` | true | |
| `loopBreaker` | true | |
| `diffBudget` | 0 | Lines; 0 sizes it per task with Haiku, -1 turns it off |

## Cost

The second opinion is one forked request per distinct irreversible command; it reuses the session's prompt cache, so you pay mostly for the cached prefix read. The diff budget is one Haiku classification per typed prompt (set `diffBudget` to a number or -1 to skip it). Everything else is local.

## Limits

A session that starts elsewhere and never names a path under the boundary is outside it; `~`, `$HOME` and other variables are matched as written, not expanded; quoting tricks (`wo""rk`), symlinks and `cd -` are beyond a static check (`cd -` and a bare `cd` fence the session to be safe). Hiding the tools needs Claude Code 2.1.325 or later (older builds ignore the `tool.list` hook and only the call guard applies). Observed on one Mac: a Desktop build 2.1.325 withholds the tool from a session that entered the boundary mid-session (a tool search before finds it, one after does not; checked by `scripts/probe-fence.sh`); the CLI 2.1.330 hides it for a session that starts inside, and in a session that starts outside and enters later it still offered the tool in a one-off verbose run, so there the call guard is what refuses (the probe checks the denial, not the offer). The list is refreshed by the engine, so a session that enters the boundary mid-turn can still see a personal tool until the call guard refuses it. Regex rules are best effort: a command built to dodge them will. This is a seatbelt against mistakes, not a sandbox.
