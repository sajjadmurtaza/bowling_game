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
        ensure_not_empty!
        ensure_valid_strike!
        ensure_valid_roll_count!
      end

      def ensure_not_empty!
        raise ArgumentError, 'Strike frame cannot have empty rolls' if rolls.empty?
      end

      def ensure_valid_strike!
        return if rolls.first >= config.strike_threshold

        raise ArgumentError, "Strike frame must have first roll of at least #{config.strike_threshold}"
      end

      def ensure_valid_roll_count!
        return if valid_roll_count?

        raise ArgumentError, "Strike frame: too many rolls (max: #{config.max_rolls_per_frame})"
      end

      def valid_roll_count?
        # Ten-pin bowling: strikes must have exactly 1 roll
        return rolls.length == 1 if config.max_rolls_per_frame == 2

        # Other bowling types: check max rolls
        rolls.length <= config.max_rolls_per_frame
      end
    end
  end
end
