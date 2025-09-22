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
        unless rolls.length >= 2 && rolls.length <= config.max_rolls_per_frame &&
               rolls.sum == config.max_pins && !config.strike?(rolls)
          # Backward compatibility: use original message for ten-pin
          if config.max_rolls_per_frame == 2 && config.max_pins == 10
            raise ArgumentError, 'Spare frame must have exactly 2 rolls summing to 10'
          else
            raise ArgumentError, "Spare frame must have 2-#{config.max_rolls_per_frame} rolls summing to #{config.max_pins}"
          end
        end
      end
    end
  end
end
