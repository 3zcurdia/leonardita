# AGENTS.md

## Project
- Ruby gem (`leonardita`) with scrapers for FI-UNAM websites; currently the DCB mentoring (`/asesorias/`) and workshops (`/talleres/`) schedules at `https://dcb.ingenieria.unam.mx/`.
- Entry point: `lib/leonardita.rb`; version in `lib/leonardita/version.rb`.
- Runtime dep: `nokogiri`. Tests: Minitest + WebMock + VCR.

## Commands
- Setup: `bin/setup` (runs `bundle install`).
- Tests and lint: `bundle exec rake` (default task runs `test` and `rubocop`).
- Single test file: `bundle exec rake test TEST=test/leonardita/dcb/schedule_scraper_test.rb`.
- Console: `bin/console` (IRB).

## Architecture
- `Leonardita::Scraper` fetches a URL with `Net::HTTP` (redirects, timeouts, UTF-8) and exposes a Nokogiri `document`. `raw_data=` lets you inject HTML.
- `Leonardita::Dcb::ScheduleScraper` turns each `<p>` heading plus `<table>` pair into `subject => [session, ...]`; columns are mapped by header text (`COLUMNS`, `WEEKDAYS`).
- `Dcb::Mentoring` and `Dcb::Workshops` only set the default `URL`.
- `Scrapper`/`ScheduleScrapper` are deprecated aliases kept for backwards compatibility.

## Conventions & Gotchas
- Files are `# frozen_string_literal: true`; double-quoted strings (RuboCop enforced).
- CI (`.github/workflows/ruby.yml`) runs tests, RuboCop and `gem build` on Ruby 3.3, 3.4 and 4.0.
- SimpleCov enforces 100% line coverage; keep it there.
- The DCB site changes its markup between semesters. Update `test/fixtures/html/schedule.html` when it does, then re-record the cassettes in `test/fixtures/vcr_cassettes/`.
- Gem packaging is git-based (`git ls-files`); new files must be tracked to be included in the gem.
