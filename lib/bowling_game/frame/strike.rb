# frozen_string_literal: true

require_relative 'base'

module BowlingGame
  module Frame
    # Strike frame (achieves strike threshold in first roll)
    class Strike < Base
      def initialize(rolls, config = nil)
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
        raise ArgumentError, 'Strike frame cannot have empty rolls' if rolls.empty?

        # Check first roll meets strike threshold
        if rolls.first < config.strike_threshold
          if config.strike_threshold == 10 && config.max_rolls_per_frame == 2
            raise ArgumentError, 'Strike frame must have exactly one roll of 10'
          else
            raise ArgumentError, "Strike frame must have first roll of at least #{config.strike_threshold}"
          end
        end

        # Check roll count
        if config.max_rolls_per_frame == 2 && rolls.length != 1
          raise ArgumentError, 'Strike frame must have exactly one roll of 10'
        end

        if rolls.length > config.max_rolls_per_frame
          raise ArgumentError, "Strike frame cannot exceed #{config.max_rolls_per_frame} rolls"
        end
      end
    end
  end
end
