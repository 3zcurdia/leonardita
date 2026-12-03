# frozen_string_literal: true

require "net/http"
require "nokogiri"
require "uri"

module Leonardita
  # Fetches an HTML page (following redirects) and exposes it as a Nokogiri document.
  class Scraper
    MAX_REDIRECTS = 5
    OPEN_TIMEOUT = 10
    READ_TIMEOUT = 30

    attr_writer :raw_data
    attr_reader :uri

    def initialize(url)
      @uri = URI.parse(url)
    end

    def raw_data
      @raw_data ||= fetch(uri)
    end

    protected

    def document
      @document ||= Nokogiri::HTML(raw_data, nil, "UTF-8")
    end

    private

    def fetch(location, redirects_left = MAX_REDIRECTS)
      response = get(location)
      case response
      when Net::HTTPSuccess then response.body.to_s.dup.force_encoding(Encoding::UTF_8)
      when Net::HTTPRedirection then follow(location, response, redirects_left)
      else raise HTTPError.new("GET #{location} responded with HTTP #{response.code}", status: response.code)
      end
    end

    def follow(location, response, redirects_left)
      raise HTTPError.new("Too many redirects fetching #{uri}", status: response.code) if redirects_left.zero?

      fetch(location + response["location"], redirects_left - 1)
    end

    def get(location)
      Net::HTTP.start(location.host, location.port, use_ssl: location.scheme == "https",
                                                    open_timeout: OPEN_TIMEOUT, read_timeout: READ_TIMEOUT) do |http|
        request = Net::HTTP::Get.new(location)
        request["User-Agent"] = "leonardita/#{VERSION} (+https://github.com/3zcurdia/leonardita)"
        http.request(request)
      end
    end
  end
end
