# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-02

### Added

- Saturday sessions (`"saturday"` in `days`).
- `Leonardita::HTTPError` (with `#status`) is raised when a page cannot be
  fetched, instead of silently parsing an error page.
- HTTP redirects are followed (up to 5), with connection timeouts and a
  `leonardita/<version>` User-Agent.
- `Leonardita.mentoring` and `Leonardita.workshops` accept `reload: true` to
  bypass the memoized result.
- `Dcb::Mentoring.new` and `Dcb::Workshops.new` accept an optional URL.
- Test suite (Minitest, WebMock, VCR and HTML fixtures) with 100% line and
  branch coverage.
- GitHub Actions CI for Ruby 3.3, 3.4 and 4.0, plus Dependabot for Bundler and
  GitHub Actions.

### Changed

- **Breaking:** requires Ruby 3.3 or newer.
- **Breaking:** `Leonardita::Scrapper` and `Leonardita::Dcb::ScheduleScrapper`
  were renamed to `Leonardita::Scraper` and `Leonardita::Dcb::ScheduleScraper`.
  The old names remain as deprecated aliases and will be removed in a future
  release.
- **Breaking:** `form_url` and `access_data` are `nil` when a session has no
  registration form or access information (previously empty strings or an
  exception).
- The schedule parser was rewritten for the current DCB page layout. Columns
  are now located by their header labels instead of fixed positions.
- `access_data` keeps line breaks and full text, including accented characters.
- Pages are fetched over HTTPS from the new DCB URLs
  (`https://dcb.ingenieria.unam.mx/asesorias/` and `/talleres/`).
- Pages are always parsed as UTF-8.
- Development dependencies moved to the `Gemfile`; Nokogiri requirement
  updated to `~> 1.16`.
- Gem metadata now points to https://github.com/3zcurdia/leonardita.

### Fixed

- The scrapers returned an empty schedule because the DCB site moved its pages
  (the old URLs redirect to a 404) and changed its markup.

## [0.1.0] - 2021-06-25

- Initial release.
- Mentoring schedule scraper.
- Workshops schedule scraper.
