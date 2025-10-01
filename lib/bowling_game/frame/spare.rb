# frozen_string_literal: true

require_relative 'base'

module BowlingGame
  module Frame
    # Spare frame (max pins in multiple rolls)
    class Spare < Base
      def initialize(rolls, config = nil)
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
        ensure_valid_spare!
      end

      def ensure_valid_spare!
        return if valid_spare?

        raise ArgumentError, "Spare frame must have #{config.max_rolls_per_frame} rolls summing to #{config.max_pins}"
      end

      def valid_spare?
        valid_roll_count? && spare_total? && not_a_strike?
      end

      def valid_roll_count?
        rolls.length.between?(2, config.max_rolls_per_frame)
      end

      def spare_total?
        rolls.sum == config.max_pins
      end

      def not_a_strike?
        !config.strike?(rolls)
      end
    end
  end
end
