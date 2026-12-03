# frozen_string_literal: true

module Leonardita
  module Dcb
    # Parses the DCB schedule pages, where every subject is a red heading
    # paragraph followed by a table with one row per session.
    class ScheduleScraper < Scraper
      WEEKDAYS = {
        "lu" => "monday",
        "ma" => "tuesday",
        "mi" => "wednesday",
        "ju" => "thursday",
        "vi" => "friday",
        "sa" => "saturday"
      }.freeze

      COLUMNS = {
        "asesor" => :name,
        "inicia" => :start_at,
        "termina" => :end_at,
        "lugar" => :classroom,
        "formulario registro" => :form_url,
        "info. acceso" => :access_data
      }.freeze

      ROW_TEMPLATE = {
        name: nil, start_at: nil, end_at: nil, days: [].freeze, classroom: nil,
        form_url: nil, access_data: nil, url: nil
      }.freeze

      URL_REGEX = %r{https?://[^\s<>'"]+}
      ACCESS_DATA_REGEX = /mostrar\('(?<data>.*?)'\)/m

      # Returns a Hash of subject name => Array of session Hashes.
      def data
        @data ||= build_data
      end

      private

      def build_data
        document.css("table").each_with_object({}) do |table, acc|
          subject = subject_for(table)
          next unless subject

          (acc[subject] ||= []).concat(scrape_table(table))
        end
      end

      def subject_for(table)
        heading = table.previous_element
        return unless heading&.name == "p"

        text = clean(heading.text)
        text unless text.empty?
      end

      def scrape_table(table)
        columns = table.css("thead th").map { |th| clean(th.text).downcase }
        table.css("tbody tr").map { |row| scrape_row(columns, row.css("td")) }
      end

      def scrape_row(columns, cells)
        row = ROW_TEMPLATE.merge(days: [])
        columns.each_with_index do |column, index|
          assign(row, column, cells[index])
        end
        row[:url] = row[:access_data]&.[](URL_REGEX)
        row
      end

      def assign(row, column, cell)
        return unless cell

        if WEEKDAYS.key?(column)
          row[:days] << WEEKDAYS[column] unless clean(cell.text).empty?
        elsif (key = COLUMNS[column])
          row[key] = cell_value(key, cell)
        end
      end

      def cell_value(key, cell)
        case key
        when :form_url then presence(cell.at_css("a")&.[]("href"))
        when :access_data then access_data(cell)
        else clean(cell.text)
        end
      end

      def access_data(cell)
        onclick = cell.at_css("[onclick]")&.[]("onclick")
        match = onclick&.match(ACCESS_DATA_REGEX)
        return presence(clean(cell.text)) unless match

        match[:data].split(%r{<br\s*/?>}i).map { |line| clean(line) }.reject(&:empty?).join("\n")
      end

      def clean(text)
        text.to_s.tr(" ", " ").squeeze(" ").strip
      end

      def presence(value)
        value = value.to_s.strip
        value.empty? ? nil : value
      end
    end
  end
end
