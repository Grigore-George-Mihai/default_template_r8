## Monolith Template

This repository serves as a default template for a monolithic Ruby on Rails (RoR) application. It includes a pre-configured setup with essential gems and tools to streamline development.

### Table of Contents

- [Installation](#installation)
- [Setup](#setup)
- [Gems](#gems)
- [Background Jobs](#background-jobs)
- [Docker Setup](#docker-setup)
- [Contact](#contact)

### Installation
Clone the repository
```bash
git clone https://github.com/Grigore-George-Mihai/default_template_r8
```

---

### Setup
**1. Rename the Application**

This will update the app name everywhere it appears (module name, titles, DB names, cable prefixes, Docker volumes, etc.).
```bash
bin/rails setup:rename_app
```

**2. Create Environment Files**

Copy environment template files into `.env.development` and `.env.test`.
```bash
bin/rails setup:copy_env
```
Then open each file and update values as needed:
- Database credentials (`POSTGRES_USER`, `POSTGRES_PASSWORD`)
- Any other environment-specific variables

**3. Set Up the Database**
```bash
bin/rails db:prepare   # Creates and migrates the database
bin/rails db:seed      # Loads seed data
```

**4. Optional Integrations**
- [Devise](https://github.com/heartcombo/devise) — Adjust configuration in `config/initializers/devise.rb` if needed.
- [Scout APM](https://github.com/scoutapp/scout_apm_ruby) — Add your SCOUT_KEY value in .env.development (or the appropriate .env file) to enable. If left blank, ScoutAPM stays disabled.
- [Rollbar](https://github.com/rollbar/rollbar-gem) — Add your ROLLBAR_ACCESS_TOKEN value in .env.development (or the appropriate .env file) to enable. If left blank, Rollbar stays disabled.
- [PgHero](https://github.com/ankane/pghero) - Add `shared_preload_libraries = 'pg_stat_statements'` to `postgresql.conf` and restart the database. if left blank, PgHero stays disabled.

 ✅ You’re now ready to start development!

---

### Gems

**Database and Monitoring**
- [Pg](https://github.com/ged/ruby-pg): PostgreSQL driver for Ruby, providing fast and efficient database connectivity.
- [PgHero](https://github.com/ankane/pghero): A tool for monitoring PostgreSQL database performance, including query insights, index suggestions, and table size analysis.
- [Pagy](https://github.com/ddnexus/pagy): Fast and lightweight pagination library. Use `pagy(:offset, collection)` in controllers; render with `@pagy.series_nav` in views.

**Authentication**
- [Devise](https://github.com/heartcombo/devise): Flexible authentication solution for Rails based on Warden.

**Background Processing**
- [Sidekiq](https://github.com/mperham/sidekiq): Efficient background processing for Ruby applications.
- [Sidekiq-Scheduler](https://github.com/moove-it/sidekiq-scheduler): Extends Sidekiq to support scheduled and recurring jobs using a simple configuration.
- [Redis](https://github.com/redis/redis-rb): Backs Sidekiq's queues, ActionCable (so jobs can push toasts and page refreshes to open pages) and the production `Rails.cache`.

**UI**
- [Tailwind CSS](https://github.com/rails/tailwindcss-rails) v4 with light and dark palettes, picked per user on the Profile page.
- [Rails Icons](https://github.com/Rails-Designer/rails_icons): `icon "name"` helper over the vendored Lucide SVGs.
- [SweetAlert2](https://sweetalert2.github.io/): confirm and form dialogs (vendored, no CDN).

**Performance Monitoring**
- [Scout APM](https://github.com/scoutapp/scout_apm_ruby): Application monitoring tool.
- [Bullet](https://github.com/flyerhzm/bullet): Detects N+1 queries and unused eager loading.
- [Rack Mini Profiler](https://github.com/MiniProfiler/rack-mini-profiler): Performance profiling tool.

**Error Tracking**
- [Rollbar](https://github.com/rollbar/rollbar-gem): Real-time error tracking and reporting.

**Code Quality & Linting**
- [Rubocop Rails Suite](https://github.com/Grigore-George-Mihai/rubocop-rails-suite): A custom suite that bundles Rubocop with various plugins for Rails projects.

**Testing**
- [Factory Bot Rails](https://github.com/thoughtbot/factory_bot_rails): Provides fixtures replacement with a straightforward definition syntax.
- [Faker](https://github.com/faker-ruby/faker): A library for generating fake data.
- [RSpec Rails](https://github.com/rspec/rspec-rails): Testing framework for Rails.
- [Shoulda Matchers](https://github.com/thoughtbot/shoulda-matchers): Simplifies testing Rails applications with RSpec.
- [SimpleCov](https://github.com/simplecov-ruby/simplecov): Code coverage analysis tool.
- [Rspec-Sidekiq](https://github.com/philostler/rspec-sidekiq): Testing framework for Sidekiq jobs.

**Security**
- [Brakeman](https://github.com/presidentbeef/brakeman): Static analysis tool for finding security vulnerabilities in Rails applications.
- [Bundler Audit](https://github.com/rubysec/bundler-audit): Scans your Gemfile for known vulnerabilities.

**Development Utilities**
- [Letter Opener Web](https://github.com/fgrehm/letter_opener_web): Preview sent emails in the browser during development at `/letter_opener`.

**Environment Management**
- [Dotenv Rails](https://github.com/bkeepers/dotenv): Loads environment variables from `.env`.

---

### Background Jobs
**Sidekiq is the default** in every environment except test (which uses the in-memory `:test` adapter).

- Sidekiq-native jobs live in `app/sidekiq/` and `include Sidekiq::Job`; recurring ones are scheduled in `config/scheduler/<env>.yml` (sidekiq-scheduler).
- Active Job (`deliver_later`, `ApplicationJob` subclasses, Active Storage, Turbo broadcasts) is also routed to Sidekiq. Mail goes to the `mailers` queue.
- Run a worker locally with `bin/dev` (Procfile.dev starts `bundle exec sidekiq`) or `docker-compose up`.
- In production, Kamal runs Sidekiq as the `job` role and Redis as the `redis` accessory (`config/deploy.yml`). Boot the accessory once with `bin/kamal accessory boot redis`.

#### Jobs talking to open pages
ActionCable runs on Redis, so a Sidekiq job can reach the user's open pages through `JobNotifier` (`app/lib/job_notifier.rb`): `JobNotifier.toast(user, message:, type:)` shows a toast, and `JobNotifier.refresh(user, scope:)` reloads every page that `turbo_stream_from current_user, :<scope>`. A controller action that starts a job answers with `enqueued_response(message, fallback:)`, which shows a toast without redirecting, so the page keeps its subscription for the job's result.

---

### Docker Setup
If you prefer to run the application inside a Docker container, follow these steps:

1. **Build the Docker image:**
```bash
docker-compose build
```

2. **Start the Application and services:**
```bash
docker-compose up
```

3. **Stop the Application:**
```bash
docker-compose down
```

4. **Remove named Volumes:**
```bash
docker-compose down --volumes
```

---

### Contact
For questions or further information, feel free to reach out via [LinkedIn](https://www.linkedin.com/in/grigore-george-mihai-73981b86/).
