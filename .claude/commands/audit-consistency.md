---
description: Audit code for stale gates, dead/unused code, and drift from CLAUDE.md — the branch diff, a path, or the whole project
argument-hint: "[full | path]  — omit to audit just the current branch's diff"
allowed-tools: Bash(git diff:*), Bash(git log:*), Bash(git status:*), Bash(git merge-base:*), Bash(date:*), Bash(find:*), Agent, Read, Grep, Glob
---

Audit code for **internal inconsistency** — the class of problem no test catches
because the code is internally consistent, just stale. Read-only: findings only.

First `Read` `.claude/audit-common.md` and follow it for modes, scope, the finding
format and the consolidated report. This file adds the brief, the buckets and the
dead-code verification.

## The brief

> You are a consistency auditor for this Rails 8.1 app (built from a SaaS template:
> Devise, Sidekiq + Redis, Hotwire, Tailwind). Follow
> `.claude/audit-common.md` → *What every auditor reads* and *Finding format*. Read
> enough sibling files to judge your scope.
>
> Hunt for:
>
> - **Stale gates / leftover conditions** — a check (`admin?`, a `nil` guard, a
>   `rescue`) an earlier refactor made meaningless. Cross-reference siblings: a fix or
>   helper one sibling (controller, service, job, Stimulus controller) adopted and the
>   others didn't is drift — compare any file in scope with two of its siblings.
> - **Code that contradicts CLAUDE.md**, and **CLAUDE.md prose that's wrong** (behaviour
>   or counts the code contradicts).
> - **Convention drift** from CLAUDE.md, `app/views/CLAUDE.md` and `spec/CLAUDE.md`
>   (`JobNotifier` / `enqueued_response`, `ErrorHandler`, nav helpers, width tiers,
>   `dark:` pairs, RSpec style).
> - **Dead / unused code**: unreferenced methods, scopes, constants, `case` arms or
>   arguments; code used **only by specs** (flag distinctly); unmounted Stimulus
>   controllers (`foo/bar_controller.js` is `foo--bar` — grep views for the kebab and
>   `data: { controller: }` forms; the unused `base/` controllers CLAUDE.md lists are
>   intentional); unrendered partials (check `JobNotifier` and `toast_stream` too); dead
>   i18n keys (match relative `t(".…")`; skip framework trees); dead named CSS classes
>   in `app/assets/tailwind/*.css` (the form builder adds `field-input-invalid`);
>   unused gems (mind railtie-only and `require: false` CLI gems); unused
>   `db/schema.rb` columns (skip `pghero_*` and Devise's; never propose an auto-drop).
>   You see a slice of the repo: tag every dead-code finding **`scoped`** and give the
>   grep you ran; the top level verifies it repo-wide.
>
> Fields per finding: **What's stale**, **Proof** (the sibling code or CLAUDE.md line).

## Buckets (project mode)

Surface: `find app config lib -type f -not -path 'app/assets/svg/*' -not -path 'app/assets/fonts/*' | sort`.

1. **Models, controllers, services, jobs & lib** — `app/models/`, `app/controllers/`,
   `app/services/`, `app/sidekiq/`, `app/jobs/`, `app/lib/`, `app/mailers/`, `lib/`
2. **Views, helpers, Stimulus & CSS** — `app/views/`, `app/helpers/`, `app/javascript/`,
   `app/assets/tailwind/`
3. **Config, dependencies & schema** — `config/`, `Gemfile`, `db/schema.rb`

## Dead-code verification (top level, before printing)

Grep each `scoped` dead-code finding once across `app/`, `spec/`, `config/`, `lib/`,
`db/schema.rb` and `Gemfile`. Drop it if real use turns up; otherwise keep it
with that grep as proof. If you act on one later, run the full suite before committing.
