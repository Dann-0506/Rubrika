# frozen_string_literal: true

module Rubrika
  module Version
    MAJOR = 0
    MINOR = 2
    PATCH = 0

    def self.to_s
      "#{MAJOR}.#{MINOR}.#{PATCH}"
    end
  end
end