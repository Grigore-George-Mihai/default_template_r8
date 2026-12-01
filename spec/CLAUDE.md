# RSpec style

Specs are required for every change — models, services, request specs for controllers,
helpers, Sidekiq jobs. RSpec + FactoryBot, never fixtures (`spec/fixtures/files/` for
`file_fixture` input files is fine).

- `{}` for expect blocks under 120 chars, `do...end` otherwise.
- `have_http_status(:ok)` with parentheses (the suite's form).
- Empty line between the request and its expectations.
- JSON responses: `response.parsed_body` (string keys: `eq("errors" => "User not found")`).
  HTML responses: `response.parsed_body.at_css(...)` (Nokogiri) for structure, or
  `response.body` with `include` for a plain string. An inline form error:
  `expect(response.parsed_body).to have_field_error("user[time_zone]", "is not a recognized time zone")`
  (`spec/support/field_error_matcher.rb`).
- Group status + body assertions in one `it`.
- Auth checks: an inline `context "when not signed in"` (and `"when signed in as a regular
  user"` for admin pages, which answer 404) per `describe` — no `shared_examples`.
- Endless helper methods are fine for one-line lookups inside a spec
  (`def admin = User.find_by!(role: :admin)`).

## Jobs

`rspec-sidekiq` is loaded and every queue is cleared before each example
(`spec/support/sidekiq_config.rb`). Assert enqueueing on the fake queue
(`expect(Reports::ExportJob.jobs.pluck("args")).to eq([[report.id]])`); run a job's
work directly with `described_class.new.perform(...)`. Broadcasts from `JobNotifier` are
stubbed and asserted on the notifier (`allow(JobNotifier).to receive(:toast)`, then
`expect(JobNotifier).to have_received(:toast).with(...)`), not on ActionCable.

## System specs

`spec/system/` (`:js` → headless Chrome) is for behaviour that only exists in the
browser — Turbo form submission (a failed save must return 422 or Turbo shows nothing),
Stimulus, theme switching, the mobile menu — not for re-checking server output the
request specs cover. Gotchas:

- Devise's test `sign_in` hands the app server the *same* `User` object, so read
  associations back with `.reload`.
- Wait on something the response causes (a path, a toast, a re-rendered error) before
  asserting on the DB — `have_no_css` passes before the request finishes.
- Chrome 158 needs `spec/support/capybara_chrome_reset_patch.rb` (why and when to
  delete it: the comment in that file).

## Bullet

Bullet raises on N+1 queries in specs (`spec/support/bullet_config.rb`), but it doesn't
see records `create`d in the same example as N+1 candidates. To test an N+1 fix, build
the records, then reload them through the query under test.
