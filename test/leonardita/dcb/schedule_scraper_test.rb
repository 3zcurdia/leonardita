# frozen_string_literal: true

require "test_helper"

module Leonardita
  module Dcb
    class ScheduleScraperTest < Minitest::Test
      def setup
        scraper = ScheduleScraper.new("https://example.test/schedule/")
        scraper.raw_data = fixture("schedule.html")
        @data = scraper.data
      end

      def test_groups_sessions_by_subject_heading
        assert_equal ["ÁLGEBRA (1120)", "FÍSICA (1328)"], @data.keys
      end

      def test_merges_tables_with_the_same_subject
        names = @data["ÁLGEBRA (1120)"].map { |session| session[:name] }

        assert_equal ["DRA. ROSALBA RODRÍGUEZ CHÁVEZ", "D.I. SOFÍA ÁVILA", "ING. LUIS HERNÁNDEZ"], names
      end

      def test_parses_a_full_session_row
        expected = {
          name: "DRA. ROSALBA RODRÍGUEZ CHÁVEZ",
          start_at: "12:00",
          end_at: "13:30",
          days: %w[tuesday thursday],
          classroom: "L-II",
          form_url: "https://forms.gle/form-1",
          access_data: nil,
          url: nil
        }

        assert_equal expected, @data["ÁLGEBRA (1120)"].first
      end

      def test_parses_online_access_data_from_the_modal_button
        session = @data["ÁLGEBRA (1120)"][1]

        assert_equal %w[saturday], session[:days]
        assert_nil session[:form_url]
        assert_equal "Sesión de Zoom\nhttps://zoom.us/j/123?pwd=abc\nID de reunión: 123", session[:access_data]
        assert_equal "https://zoom.us/j/123?pwd=abc", session[:url]
      end

      def test_maps_columns_by_header_and_tolerates_missing_cells
        pedro, ana = @data["FÍSICA (1328)"]

        assert_equal %w[monday], pedro[:days]
        assert_equal "A-101", pedro[:classroom]
        assert_equal "Salón A-101", pedro[:access_data]
        assert_nil pedro[:form_url]
        assert_equal({ name: "ING. ANA LÓPEZ", start_at: nil, end_at: nil, days: [], classroom: nil,
                       form_url: nil, access_data: nil, url: nil }, ana)
      end

      def test_memoizes_data
        scraper = ScheduleScraper.new("https://example.test/schedule/")
        scraper.raw_data = fixture("schedule.html")

        assert_same scraper.data, scraper.data
      end
    end
  end
end
