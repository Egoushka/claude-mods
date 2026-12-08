---
title: "voice"
description: "Keep replies plain and backed by evidence: strip filler and AI tells, and flag factual claims that cite no source."
order: 17
section: "Guides"
---

voice has two parts, each with its own switch. The full reference is the mod's [README](../../mods/voice/README.md).

## Install

```bash
claude plugin install voice --marketplace Egoushka/claude-mods
```

At the prompt of a terminal session, the same is `/plugin install voice --marketplace Egoushka/claude-mods`. Settings are described in [Settings](#settings). Set them with `/plugin configure voice@claude-mods`, or from a shell ([Configuration](configuration.md#set-an-option)). Changes apply after you restart Claude Code.


## Slop filter

voice rewrites the text of the model's replies before they are stored. Thinking and tool-use blocks are never touched.

| Removed | Examples |
|---|---|
| Praise openers (at a sentence, line or list-item start) | "Great question!", "You're absolutely right, ..." |
| Closers (last line only, never one that mentions code or a link) | "I hope this helps!", "Let me know if you have questions." |
| Filler adverbs | honestly, genuinely, truthfully |
| Throat-clearing | "it's worth noting that", "needless to say" |
| Swapped words | straightforward becomes simple, delve becomes dig |

Fenced code, inline code, URLs, quoted text and `>` blockquote lines are never touched. A reply that would end up empty is kept as it was. The status line shows `voice: 5 edits`. In `flag` mode it shows `voice: 5 flagged` and nothing is rewritten.

You know it worked when the status line shows an edit count after a reply that opened with praise.

Add your own phrases with `extraPhrases`: comma-separated phrases, or `/regex/flags` entries.

```text title="Example extraPhrases"
leverage, /\bseamless(ly)?\b/i
```

A known limit: a capitalised word at a sentence start may be a lowercase identifier written without backticks ("Honestly, npm is fine" becomes "Npm is fine").

## Evidence auditor

After an answer, voice asks a small model to list factual claims about code or systems that cite no file:line, command output or URL. It runs after the turn, so it never delays the answer. A row above the prompt reads `voice: 3 claims in the last reply cite no source` with two buttons:

- **Ask for sources** submits a prompt listing the claims and asking Claude to cite file:line, command output or a URL for each, or mark it UNKNOWN.
- **Dismiss** hides the row. The next turn also clears it.

Skipped: refused, aborted or errored turns, subagent runs, answers shorter than `auditMinLength`, and answers with fewer than three code or system signals. The auditor is a model judging text it cannot check against the code, so treat the list as leads: it finds missing citations, not false statements.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `slopFilter` | on | turn the filter off entirely |
| `mode` | `rewrite` | `rewrite` edits the stored text; `flag` only counts |
| `extraPhrases` | empty | extra phrases or `/regex/flags` to delete |
| `audit` | on | turn the auditor off |
| `auditModel` | `haiku` | alias or id for the audit call |
| `auditMinLength` | 600 | characters an answer needs before it is audited |

## Cost

The slop filter makes no model calls. The auditor makes one model call per qualifying answer (input cut at 12,000 characters, output capped at 700 tokens). **Ask for sources** costs one normal turn.
