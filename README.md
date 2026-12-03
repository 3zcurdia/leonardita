# Leonardita

[![Ruby CI](https://github.com/3zcurdia/leonardita/actions/workflows/ruby.yml/badge.svg)](https://github.com/3zcurdia/leonardita/actions/workflows/ruby.yml)
[![Gem Version](https://badge.fury.io/rb/leonardita.svg)](https://rubygems.org/gems/leonardita)

Scraping tools for the websites of the Engineering Faculty (Facultad de
Ingeniería) of UNAM. It currently supports the schedules published by the
Division of Basic Sciences (DCB):

- [Asesorías](https://dcb.ingenieria.unam.mx/asesorias/) (mentoring sessions)
- [Talleres](https://dcb.ingenieria.unam.mx/talleres/) (workshops)

## Requirements

Ruby 3.3 or newer (tested on 3.3, 3.4 and 4.0).

## Installation

Add this line to your application's Gemfile:

```ruby
gem "leonardita"
```

And then execute:

    $ bundle install

Or install it yourself as:

    $ gem install leonardita

## Usage

The module methods return the schedule as a `Hash` of subject name to an
`Array` of sessions:

```ruby
require "leonardita"

Leonardita.mentoring # DCB asesorías
Leonardita.workshops # DCB talleres
# => {
#   "ÁLGEBRA (1120)" => [
#     {
#       name: "D.I. SOFÍA MAGDALENA ÁVILA BECERRIL",
#       start_at: "16:00",
#       end_at: "18:00",
#       days: ["thursday"],
#       classroom: "En línea",
#       form_url: "https://forms.gle/...",
#       access_data: "https://cuaed-unam-mx.zoom.us/j/...\nID de reunión: ...",
#       url: "https://cuaed-unam-mx.zoom.us/j/..."
#     },
#     ...
#   ],
#   ...
# }
```

| Key           | Description |
| ------------- | ----------- |
| `name`        | Mentor or instructor |
| `start_at`, `end_at` | Session time (`"HH:MM"`) |
| `days`        | Weekdays in English, from `"monday"` to `"saturday"` |
| `classroom`   | Room, or `"En línea"` for online sessions |
| `form_url`    | Registration form, `nil` when there is none |
| `access_data` | Access instructions for online sessions (multi-line), `nil` otherwise |
| `url`         | First URL found in `access_data` |

Results are memoized for the life of the process. Pass `reload: true` to fetch
them again:

```ruby
Leonardita.mentoring(reload: true)
```

You can also use the scrapers directly:

```ruby
scraper = Leonardita::Dcb::Mentoring.new # or Leonardita::Dcb::Workshops.new
scraper.raw_data # HTML source
scraper.data     # parsed schedule

# Parse HTML you already have (for example, a saved copy of the page)
scraper = Leonardita::Dcb::Workshops.new
scraper.raw_data = File.read("talleres.html")
scraper.data
```

Pages that cannot be fetched raise `Leonardita::HTTPError` (a subclass of
`Leonardita::Error`), which exposes the HTTP `status`.

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then run
`bundle exec rake` to run the tests and RuboCop. You can also run `bin/console`
for an interactive prompt.

Integration tests replay VCR cassettes stored in `test/fixtures/vcr_cassettes`.
Delete a cassette to re-record it against the live site. Parser edge cases are
covered with the HTML fixture in `test/fixtures/html`.

To install this gem onto your local machine, run `bundle exec rake install`. To
release a new version, update the version number in
`lib/leonardita/version.rb` and the `CHANGELOG.md`, then run
`bundle exec rake release`, which will create a git tag for the version, push
git commits and the created tag, and push the `.gem` file to
[rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at
https://github.com/3zcurdia/leonardita. This project is intended to be a safe,
welcoming space for collaboration, and contributors are expected to adhere to
the [code of conduct](https://github.com/3zcurdia/leonardita/blob/main/CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the
[MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the Leonardita project's codebases, issue trackers,
chat rooms and mailing lists is expected to follow the
[code of conduct](https://github.com/3zcurdia/leonardita/blob/main/CODE_OF_CONDUCT.md).
