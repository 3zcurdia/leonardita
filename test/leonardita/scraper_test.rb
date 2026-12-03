# frozen_string_literal: true

require "test_helper"

module Leonardita
  class ScraperTest < Minitest::Test
    class TitleScraper < Scraper
      def title = document.at_css("title").text
    end

    def test_fetches_and_parses_utf8_html
      stub_request(:get, "https://example.test/")
        .with(headers: { "User-Agent" => %r{\Aleonardita/#{Regexp.escape(VERSION)}} })
        .to_return(body: "<html><head><title>Ingeniería</title></head></html>".b)

      scraper = TitleScraper.new("https://example.test/")

      assert_equal "Ingeniería", scraper.title
      assert_equal Encoding::UTF_8, scraper.raw_data.encoding
    end

    def test_follows_relative_and_absolute_redirects
      stub_request(:get, "http://example.test/index.php/a/").to_return(status: 301, headers: { "Location" => "/a/" })
      stub_request(:get, "http://example.test/a/")
        .to_return(status: 302, headers: { "Location" => "https://example.test/a/" })
      stub_request(:get, "https://example.test/a/").to_return(body: "ok")

      assert_equal "ok", Scraper.new("http://example.test/index.php/a/").raw_data
    end

    def test_raises_on_too_many_redirects
      stub_request(:get, "https://example.test/loop").to_return(status: 302, headers: { "Location" => "/loop" })

      error = assert_raises(HTTPError) { Scraper.new("https://example.test/loop").raw_data }

      assert_match(/Too many redirects/, error.message)
      assert_equal 302, error.status
    end

    def test_raises_on_http_errors
      stub_request(:get, "https://example.test/missing").to_return(status: 404)

      error = assert_raises(HTTPError) { Scraper.new("https://example.test/missing").raw_data }

      assert_equal 404, error.status
      assert_kind_of Leonardita::Error, error
    end

    def test_http_error_status_is_optional
      assert_nil HTTPError.new("boom").status
    end

    def test_raw_data_can_be_injected
      scraper = Scraper.new("https://example.test/")
      scraper.raw_data = "<html></html>"

      assert_equal "<html></html>", scraper.raw_data
    end
  end
end
