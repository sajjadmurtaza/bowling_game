# frozen_string_literal: true

require_relative 'base'

module BowlingGame
  module Frame
    # Spare frame (10 pins in two rolls)
    class Spare < Base
      def initialize(rolls)
        super
        validate_rolls!
      end

      def spare?
        true
      end

      def bonus_multiplier
        1
      end

      private

      def validate_rolls!
        return if rolls.length == 2 && rolls.sum == MAX_PINS

        raise ArgumentError, 'Spare frame must have exactly 2 rolls summing to 10'
      end
    end
  end
end
