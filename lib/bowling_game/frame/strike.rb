# frozen_string_literal: true

require_relative 'base'

module BowlingGame
  module Frame
    # Strike frame (10 pins in first roll)
    class Strike < Base
      def initialize(rolls)
        super
        validate_rolls!
      end

      def strike?
        true
      end

      def bonus_multiplier
        2
      end

      private

      def validate_rolls!
        return if rolls.length == 1 && rolls.first == MAX_PINS

        raise ArgumentError, 'Strike frame must have exactly one roll of 10'
      end
    end
  end
end
