# claude-mods

Public marketplace of Claude Code mods (`mods/*`, listed in `.claude-plugin/marketplace.json`). A change on `main` reaches everyone who installed from it.

## Landing

This repo lands directly through the landing service (`ws ship`, `land = true` in workspace `repos.toml`; D-274): no PR, no rebase turn, GitHub is the mirror.

- The check is the mods the diff touches: `claude plugin validate` and `claude plugin test` on each changed `mods/<name>/`, plus `claude plugin validate .`. A change under `.claude-plugin/` or `scripts/` runs every mod. Cold, one mod is about 1 minute on a loaded box, the full set about 2.5 minutes. A docs-only or prose-only diff runs nothing.
- The net is the `ci` workflow on `main` (the full pass on every push, also after a landing). A red newest `ci` run on `main` closes the breaker: the next change ships as a PR until `main` is green.
- A change under `.github/workflows/` always stays a PR (a second reader).
- After a landing, the mirror push fires the same push workflows a merge did (`ci` and `readme`, both green after the first landing, 2026-12-13); there is no release, deploy or pin step. Dependabot PRs still go through `dependabot-automerge` on GitHub.
- `scripts/check.sh` also type-checks but needs `claude-code.d.ts`, which only a loaded mod gets; the landing check does not run it.
