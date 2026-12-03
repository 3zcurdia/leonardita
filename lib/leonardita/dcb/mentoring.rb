# frozen_string_literal: true

module Leonardita
  module Dcb
    # Mentoring (asesorías) schedule of the Division of Basic Sciences (DCB).
    class Mentoring < ScheduleScraper
      URL = "https://dcb.ingenieria.unam.mx/asesorias/"

      def initialize(url = URL)
        super
      end
    end
  end
end
