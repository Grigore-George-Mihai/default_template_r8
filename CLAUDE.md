# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a Rails 8.1 SaaS boilerplate template. It uses PostgreSQL 16, Redis 7 (Sidekiq, ActionCable and production `Rails.cache`), Devise for authentication, Tailwind CSS v4, Turbo/Stimulus, and Kamal for deployment. Ruby 3.4.13 via rvm (3.4.0–3.4.12 have CVE-2026-132825), gemset in `.ruby-gemset`; in a non-interactive shell run `source ~/.rvm/scripts/rvm` first.

## Where conventions live

- **Nested `CLAUDE.md`** (auto-load when you read a file in that directory; read one explicitly when your work affects that layer without opening a file there): `app/views/` (partials, nav, buttons, forms, tables, page widths, dialogs), `spec/` (RSpec style, jobs, system specs, Bullet), `db/` (migrations).
- **Skills:** `rails-idioms` (Ruby / Rails idioms) and `js-idioms` (Stimulus conventions, base-controller helpers, SweetAlert2, toasts, vendored JS / CSS). A new base-controller helper is documented in `js-idioms`, not here.
- **Commands** (read-only audits, findings only): `/audit-rails8`, `/audit-js`, `/audit-consistency`, each taking no argument (branch diff), a path, or `full`. They share `.claude/audit-common.md`; declined findings go in `.claude/audit-ignore.md`.
- **Agents:** `rails-explorer` (read-only codebase research) and `rspec-runner` (runs specs, reports only failures).

## Development Commands

```bash
bin/dev                          # Start dev server (Rails + Tailwind watcher)
bin/setup                        # Full setup: install deps, copy .env files, prepare DB, start server
bin/setup --skip-server          # Setup without starting server
bin/setup --reset                # Setup and reset DB
bin/rails setup:copy_env         # Copy .env.*.template → .env.* files
bin/rails setup:rename_app       # Rename the application globally
```

`setup:rename_app` is how the template becomes a real project — it rewrites the module, DB, Docker and Kamal names in every form (Title, CamelCase, snake_case, SCREAMING_SNAKE). Don't hand-edit those names.

## Testing

```bash
bundle exec rspec                          # Full test suite
bundle exec rspec spec/models/user_spec.rb # Single file
bundle exec rspec spec/models/user_spec.rb:9 # Single test by line
bundle exec rspec --only-failures          # Re-run failures
bundle exec rspec spec/system              # System specs only (`:js` ones in headless Chrome)
```

System specs (`spec/system/`, `type: :system`) run on `rack_test`; tag one `:js` to run it in headless Chrome via Selenium (`spec/support/capybara.rb`, helpers in `SystemSpecHelpers`); Google Chrome must be installed, Selenium Manager fetches chromedriver. Failure screenshots go to `tmp/capybara` (uploaded by CI). `Capybara.enable_aria_label` is on, and Devise `sign_in` works in system specs. `spec/support/capybara_chrome_reset_fix.rb` works around Capybara 3.40.0's per-example reset, which Chrome 158 rejects (teamcapybara/capybara#2865); it stops applying past 3.40.0, so delete it once `Gemfile.lock` moves on (`spec/system/capybara_reset_spec.rb` guards it). Tag a `:js` system spec `:mobile` to run it at 390×844 (separate named driver, so the size doesn't leak into desktop specs). Chrome's password manager and breach detection are disabled in the test browser (`HEADLESS_CHROME_OPTIONS`) — its bubble outlives Capybara's reset and made later form sign-ins silently not submit. Keep them off. They don't run inside the Docker dev image (no Chrome there).

SimpleCov runs automatically with RSpec; coverage excludes bin, db, spec, config. Specs run in random order (`--seed N` to reproduce).

`app/assets/builds/` is not committed. The layout needs the compiled stylesheet, so on a fresh clone run `bin/rails test:prepare` (tailwindcss-rails hooks its build into it; `bin/dev` also works) before specs — otherwise they fail with `Propshaft::MissingAssetError`. CI runs it together with `db:test:prepare`.

## Linting & Security

```bash
bin/rubocop                  # Lint (inherits rubocop-rails-suite, Ruby 3.4 target)
bin/brakeman --no-pager      # Rails security scan
bin/bundler-audit            # Gem vulnerability scan
bin/importmap audit          # JS dependency security scan
```

## Architecture

### Authentication & Authorization

- Devise with `user` / `admin` role enum on the `User` model
- `ApplicationController` enforces `authenticate_user!` globally
- Admin-only routes (`/sidekiq`, `/pghero`) guarded by `->(user) { user.admin? }`
- Devise sanitizer permits `first_name` and `last_name` (sign-up and account update) and `time_zone` (account update)
- CSP nonce is stored in the session (`session[:csp_nonce]`), not `request.session.id` (blank on first visit) and not per-request (breaks Turbo-tracked importmap). Don't change it to either.
- Custom flash types: `:success, :error, :warning, :info` (plus Rails' `:notice` / `:alert`). Flash renders as a toast (below).
- `ErrorHandler` (included in `ApplicationController`) turns `RecordNotFound` / `RecordInvalid` / `ParameterMissing` into an error toast (Turbo Stream), a redirect back with an alert (HTML, so an unknown id redirects instead of 404ing) or JSON; `ErrorMessages.not_found` names the model instead of showing the SQL.
- **Profile** (`devise/registrations/edit`): name, email, password, theme and time zone. `User#time_zone` (default UTC, validated against `ActiveSupport::TimeZone`) wraps every signed-in request in `Time.use_zone` (`ApplicationController#use_user_time_zone`), so use `Time.current`, never `Time.now`.

### Frontend

- Tailwind CSS v4 (`app/assets/tailwind/application.css` imports the component files: `theme.css`, `inputs.css`, `buttons.css`, `tables.css`, `icons.css`, `pagy.css`, `sweetalert.css`, `fonts.css`): a base-layer rule restores the v3 `gray-200` default border colour (`gray-700` on dark palettes; v4 uses `currentColor`), so a bare `border` is light grey; add `border-<colour>` only to override it.
- **Themes:** `User#theme` (`light`, or the dark palettes `slate`/`zinc`/`neutral`/`stone`) goes on `<html data-theme>`, picked on the Profile page (`base--theme`, `PATCH /users/theme`); `application.js` carries it over Turbo page swaps. A dark palette swaps the `--bg-*` tokens and remaps `--color-gray-*` to its scale, and `dark:` applies under any non-light palette, so every colour class needs its `dark:` pair (`text-gray-900 dark:text-white`, `text-gray-500 dark:text-gray-400`, tinted `bg-x-50 dark:bg-x-500/10`…); prefer the tokens (`bg-(--bg-surface)`, `border-(--ui-border)`) over `bg-white`. The accent is slate on every palette (buttons `slate-700`, links `text-slate-600 dark:text-slate-300 hover:underline`); only the logo is indigo.
- Icons are rails_icons (Lucide, SVGs in `app/assets/svg/icons/lucide/`); the font is Geist (vendored in `app/assets/fonts/`) with a one-step-larger text scale (`theme.css`).
- **Header:** sticky (`z-30`), menus are `<details name="nav-menu">` closed by `base--nav-dropdown`; links come from `nav_link` / `nav_menus` / `admin_tool_links` (`ApplicationHelper`). **Toasts** stack in the layout's `#toasts` (`fixed top-16 z-20`, under the header and its menus). Don't add per-menu z-indexes.
- **Generic Stimulus controllers** in `controllers/base/`, not yet used by a page: `list-filter` (filter a list as you type, in the browser; `data-filter-text` on items), `auto-submit` (submit the form on change), `disable-on-submit` / `clear-on-submit` / `submit-on-enter` (on a field), `poll` (reload a `<turbo-frame src>` on an interval), `job-event` (re-dispatches a `JobNotifier.event` as a document `job:event`). Keep them. `confirm` (SweetAlert2 confirm before a form submits) is used by the Profile's Delete Account.
- Third-party JS is vendored in `vendor/javascript/` (SweetAlert2), nothing loads from a CDN (the CSP allows `script-src :self`).

### Background Jobs

- **Sidekiq** (concurrency via `SIDEKIQ_CONCURRENCY` env var, default 5) with queue priorities: `critical → default → mailers → maintenance`
- **Sidekiq-Scheduler** for recurring tasks defined in `config/scheduler/<env>.yml` (development and production configs provided)
- Job classes live in `app/sidekiq/` and `include Sidekiq::Job`
- **Active Job adapter is Sidekiq** (set explicitly in `config/environments/{development,production}.rb`; `test.rb` uses `:test`). So `perform_later`/`deliver_later` also go to Sidekiq; mail uses the `mailers` queue.
- **No Solid gems** (solid_queue/cache/cable, `bin/jobs` and their extra production databases were removed on purpose). Don't add them back.
- **ActionCable runs on Redis** in development and production (`config/cable.yml`, `REDIS_CABLE_URL`; test uses the `:test` adapter), so Sidekiq jobs can reach open pages through `JobNotifier` (`app/lib/`): `toast(user, …)` appends `shared/_toast` to `#toasts` (the layout subscribes to `[current_user, :jobs]`), `event(user, name:)` fires a document `job:event` on the user's pages, `replace(user, target:, partial:, locals:)` swaps one element (rendered in the user's time zone), and `refresh(user, scope:)` reloads pages that `turbo_stream_from current_user, :<scope>`. A job enqueued with `set(silent: true)` runs with its toasts muted (`SilentJobMiddleware`, `config/initializers/sidekiq.rb`). An action that starts a job answers with `ApplicationController#enqueued_response` (toast + optional streams, no redirect) so the page keeps its subscription. After changing `cable.yml`, restart `bin/dev` and Sidekiq.
- Production (Kamal): Sidekiq runs as the `job` role, Redis as the `redis` accessory (`config/deploy.yml`)

### Performance & Monitoring

- **Bullet** (N+1 detection) enabled in development
- **Rack Mini Profiler** available in development (optional require)
- **Scout APM** — enabled when `SCOUT_KEY` env var is set
- **PgHero** for PostgreSQL monitoring; query stats captured hourly and cleared weekly via Sidekiq jobs
- **Rollbar** for error tracking — enabled when `ROLLBAR_ACCESS_TOKEN` is set

### Testing Patterns

- **FactoryBot** syntax methods included globally (`create(:user)`)
- **Shoulda Matchers** for model validations/associations
- **Transactional fixtures** enabled — database is rolled back between tests
- **Faker** for test data generation

### Environment Variables

Copy templates before first run:
```bash
bin/rails setup:copy_env
```
`.env.development.template` covers: DB credentials, seed user credentials, the three Redis URLs (cache db 0 — production only, dev uses the memory store; Sidekiq db 1; ActionCable db 2), Sidekiq concurrency, Scout APM key, Rollbar token. `.env.test.template` covers only DB credentials. Leaving optional values blank (Scout, Rollbar) disables those features cleanly — the initializers already handle it, so don't add fallback logic for missing keys.

### Docker

`docker-compose.yml` runs PostgreSQL 16 (with `pg_stat_statements`), Redis 7, Rails app, Sidekiq worker, and a Tailwind watcher (`css` service). Use `Dockerfile.dev` for development, `Dockerfile` for production.

### Deployment

Kamal is configured in `config/deploy.yml`. Production uses the `redis` accessory for Sidekiq (db 1), ActionCable (db 2) and `Rails.cache` (db 0); the URLs are set in `config/deploy.yml`. SSL is off by default (Rails generator default): to enable it, uncomment the Kamal `proxy` block (`ssl: true` + real `host`) and `assume_ssl`/`force_ssl` in `production.rb` together. The production image excludes the `development` and `test` gem groups.
