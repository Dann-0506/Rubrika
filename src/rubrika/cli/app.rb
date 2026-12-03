# frozen_string_literal: true

module Rubrika
  module CLI
    class App
      def run(args)
        if args.empty?
          Banner.display
        end
      end
    end
  end
end