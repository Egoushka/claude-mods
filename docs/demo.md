# Demo: install guardrails and run its tests

One real run, 2026-12-08, in a fresh home directory with no Claude account signed in: Claude Code 2.1.303 from npm,
this repo cloned to `/tmp/demo`, then the commands below. Nothing here calls a model.

```text
$ claude --version
2.1.303 (Claude Code)

$ claude plugin marketplace add ./
Adding marketplace…✔ Successfully added marketplace: claude-mods (declared in user settings)

$ claude plugin install guardrails@claude-mods
Installing plugin "guardrails@claude-mods"...✔ Successfully installed plugin: guardrails@claude-mods (scope: user)
9 userConfig options not yet set — run /plugin configure guardrails@claude-mods in Claude Code, or pass --config KEY=VALUE.

$ claude plugin list
Installed plugins:

  ❯ guardrails@claude-mods
    Version: 0.1.4
    Read from: /tmp/demo/claude-mods/mods/guardrails
    Scope: user
    Status: ✔ enabled


$ claude plugin test mods/guardrails

tests/guardrails.test.ts:
(pass) rules > masks known secret shapes and keeps placeholders [94.19ms]
(pass) rules > code that reads a secret is not masked; env-style assignments are [19.27ms]
(pass) rules > flags irreversible commands and leaves safe ones [17.83ms]
(pass) rules > shell corrections [44.61ms]
(pass) rules > boundary [2.71ms]
(pass) rules > a built-in tool naming a path under the boundary marks the session [22.24ms]
(pass) rules > relative paths are resolved against the session folder [7.87ms]
(pass) rules > the tool list drops what the boundary forbids [14.80ms]
(pass) rules > repo from remote [6.89ms]
(pass) hooks > a fenced session cannot call a fenced tool [1250.80ms]
(pass) hooks > a session that started outside is fenced once it touches a path inside [451.32ms]
(pass) hooks > a session that cds into the fenced folder by a relative path is fenced [1055.18ms]
(pass) hooks > a new session start forgets that mark [414.81ms]
(pass) hooks > a fenced tool is stopped when the session folder is unknown [188.41ms]
(pass) hooks > an inside-only tool is also stopped when the folder is unknown [741.19ms]
(pass) hooks > an inside-only tool works once a session has entered the boundary [408.30ms]
(pass) hooks > without a boundary nothing is fenced [1076.04ms]
(pass) hooks > the loop breaker stops the fourth identical failure [397.97ms]

 18 pass
 0 fail
Ran 18 tests across 1 file. [8.80s]
```
