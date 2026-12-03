# frozen_string_literal: true

require_relative "leonardita/version"
require_relative "leonardita/scraper"
require_relative "leonardita/dcb/schedule_scraper"
require_relative "leonardita/dcb/mentoring"
require_relative "leonardita/dcb/workshops"

# Scrapers for the Engineering Faculty (FI) of UNAM websites.
module Leonardita
  class Error < StandardError; end

  # Raised when a page cannot be fetched (non-2xx status or too many redirects).
  class HTTPError < Error
    attr_reader :status

    def initialize(message, status: nil)
      @status = status&.to_i
      super(message)
    end
  end

  # @deprecated Use Leonardita::Scraper
  Scrapper = Scraper
  deprecate_constant :Scrapper

  module Dcb
    # @deprecated Use Leonardita::Dcb::ScheduleScraper
    ScheduleScrapper = ScheduleScraper
    deprecate_constant :ScheduleScrapper
  end

  # DCB mentoring (asesorías) schedule, grouped by subject. Memoized; pass
  # `reload: true` to fetch it again.
  def self.mentoring(reload: false)
    @mentoring = nil if reload
    @mentoring ||= Dcb::Mentoring.new.data
  end

  # DCB workshops (talleres) schedule, grouped by subject. Memoized; pass
  # `reload: true` to fetch it again.
  def self.workshops(reload: false)
    @workshops = nil if reload
    @workshops ||= Dcb::Workshops.new.data
  end
end
