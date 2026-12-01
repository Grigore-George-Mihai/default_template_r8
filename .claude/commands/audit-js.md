---
description: Audit JavaScript / Stimulus code for house-style drift and modern-JS idioms the code hasn't picked up yet
argument-hint: "[full | path]  — omit to audit just the current branch's diff"
allowed-tools: Bash(git diff:*), Bash(git log:*), Bash(git status:*), Bash(git merge-base:*), Bash(date:*), Bash(find:*), Agent, Read, Grep, Glob
---

Audit JavaScript / Stimulus code for **house-style drift and modern-JS idioms** — a
controller re-implementing a base helper, raw DOM where a Stimulus primitive fits, or a
hand-rolled expression a built-in already expresses. Read-only: findings only.

First `Read` `.claude/audit-common.md` and follow it for modes, scope, the finding
format and the consolidated report. This file adds the brief and the baseline pass.

- **Diff mode** is restricted to `app/javascript/`; if the diff touches no JS, say so
  and stop.
- **Project mode** surface: `find app/javascript -name '*.js' | sort`. While it's small (the
  `base/` controllers plus a few app ones), run it **inline**, not as subagents.

## The brief

> You are a JavaScript / Stimulus auditor for this Rails app (importmap, vendored modules, no build
> step). Follow `.claude/audit-common.md` → *What every auditor reads* and *Finding
> format*. **The catalog is the `js-idioms` skill — read it in full; it is the list of
> what to hunt, the carve-outs not to flag, and the swaps whose semantics differ.**
> Read `app/views/CLAUDE.md` too when the scope touches markup, and the view that mounts
> each controller (grep `app/views` for its `--` identifier).
>
> Hunt, in order of value: re-implemented base helpers (*House-style checklist*), raw
> DOM where a primitive fits (*Stimulus primitives*), HTML built in JS (user-entered text
> is untrusted — an injection risk), unbalanced listeners or timers and `async` lifecycle
> callbacks (*Lifecycle hygiene*), then *Modern JS idioms*. Also flag the same helper
> logic duplicated across two controllers — it belongs in the base.
>
> Fields per finding: **Current form**, **House-style / idiomatic form**, **Why it's
> better**, **Confidence** — `high` for widely-baseline idioms, `low — verify baseline`
> (name the API) for recent ones. Severity: **blocker** an unbalanced listener/timer, an
> `async` lifecycle callback, or HTML from interpolated data; **should-fix** a clean
> house-style win; **nit** a stylistic swap.

## Baseline pass

There's no JS verifier agent. Send every `low — verify baseline` finding, plus any
proposed API you don't know to be widely baseline, to **one** `general-purpose`
subagent with WebSearch (MDN / web.dev Baseline status). Drop or down-rank what isn't
broadly baseline; don't round-trip `?.`, `??`, `closest`, `classList.toggle`,
`replaceChildren` and the like. Without WebSearch, say so and mark those findings
`baseline-unconfirmed`.
