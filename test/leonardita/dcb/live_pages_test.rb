# frozen_string_literal: true

require "test_helper"

module Leonardita
  module Dcb
    class LivePagesTest < Minitest::Test
      def test_mentoring_schedule
        data = VCR.use_cassette("dcb_mentoring") { Mentoring.new.data }

        assert_operator data.size, :>, 10
        assert_includes data.keys, "ÁLGEBRA (1120)"
        assert_valid_sessions data
      end

      def test_workshops_schedule
        data = VCR.use_cassette("dcb_workshops") { Workshops.new.data }

        assert_operator data.size, :>, 5
        assert_includes data.keys, "ÁLGEBRA (1120)"
        assert_valid_sessions data
      end

      def test_default_urls
        assert_equal URI("https://dcb.ingenieria.unam.mx/asesorias/"), Mentoring.new.uri
        assert_equal URI("https://dcb.ingenieria.unam.mx/talleres/"), Workshops.new.uri
      end

      private

      def assert_valid_sessions(data)
        sessions = data.values.flatten

        assert(sessions.all? { |session| session[:name] && session[:start_at] =~ /\A\d{1,2}:\d{2}\z/ })
        assert(sessions.all? { |session| (session[:days] - ScheduleScraper::WEEKDAYS.values).empty? })
        assert(sessions.any? { |session| session[:url]&.start_with?("https://") })
      end
    end
  end
end
