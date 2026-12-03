# frozen_string_literal: true

require "test_helper"

class LeonarditaTest < Minitest::Test
  def teardown
    Leonardita.instance_variable_set(:@mentoring, nil)
    Leonardita.instance_variable_set(:@workshops, nil)
  end

  def test_that_it_has_a_version_number
    refute_nil ::Leonardita::VERSION
  end

  def test_mentoring_is_memoized_until_reload
    stub = stub_page(Leonardita::Dcb::Mentoring::URL)

    first = Leonardita.mentoring

    assert_same first, Leonardita.mentoring
    assert_requested stub, times: 1

    Leonardita.mentoring(reload: true)

    assert_requested stub, times: 2
  end

  def test_workshops_is_memoized_until_reload
    stub = stub_page(Leonardita::Dcb::Workshops::URL)

    assert_equal ["ÁLGEBRA (1120)", "FÍSICA (1328)"], Leonardita.workshops.keys
    Leonardita.workshops
    Leonardita.workshops(reload: true)

    assert_requested stub, times: 2
  end

  def test_deprecated_constants_are_still_available
    original = Warning[:deprecated]
    Warning[:deprecated] = false

    assert_same Leonardita::Scraper, Leonardita::Scrapper
    assert_same Leonardita::Dcb::ScheduleScraper, Leonardita::Dcb::ScheduleScrapper
  ensure
    Warning[:deprecated] = original
  end

  private

  def stub_page(url)
    stub_request(:get, url).to_return(body: fixture("schedule.html"))
  end
end
