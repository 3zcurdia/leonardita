# frozen_string_literal: true

module Leonardita
  module Dcb
    # Workshops (talleres) schedule of the Division of Basic Sciences (DCB).
    class Workshops < ScheduleScraper
      URL = "https://dcb.ingenieria.unam.mx/talleres/"

      def initialize(url = URL)
        super
      end
    end
  end
end
