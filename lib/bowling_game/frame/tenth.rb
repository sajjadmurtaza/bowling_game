# frozen_string_literal: true

require_relative 'base'

module BowlingGame
  module Frame
    # Tenth frame (special rules for strikes and spares)
    class Tenth < Base
      def initialize(rolls, config = nil)
        super
        validate_rolls!
      end

      def strike?
        return false if rolls.empty?

        config.strike?([rolls.first])
      end

      def spare?
        return false if strike? || rolls.length < 2

        config.spare?(rolls[0..1])
      end

      # Tenth frame doesn't provide bonus to other frames
      def bonus_multiplier
        0
      end

      # Tenth frame uses all its rolls for scoring
      def base_score
        rolls.sum
      end

      private

      def validate_rolls!
        ensure_valid_roll_count!

        case rolls.length
        when 1 then check_single_roll!
        when 2 then check_two_rolls!
        when 3 then check_three_rolls!
        end
      end

      def ensure_valid_roll_count!
        return if rolls.length.between?(1, 3)

        raise ArgumentError, 'Tenth frame must have 1-3 rolls'
      end

      def check_single_roll!
        return unless incomplete_strike?

        raise ArgumentError, "Tenth frame with one roll must be less than #{config.strike_threshold} (incomplete)"
      end

      def check_two_rolls!
        if first_roll_strike?
          ensure_valid_second_roll_after_strike!
        elsif exceeds_pin_limit?
          raise ArgumentError, "First two rolls cannot exceed #{config.max_pins} pins in tenth frame"
        end
      end

      def check_three_rolls!
        if first_roll_strike?
          ensure_valid_strike_combination!
        elsif spare_in_first_two?
          ensure_valid_third_roll_after_spare!
        else
          raise ArgumentError, 'Tenth frame can only have 3 rolls after strike or spare'
        end
      end

      # Helper predicates
      def incomplete_strike?
        rolls.first >= config.strike_threshold
      end

      def first_roll_strike?
        return false if rolls.empty?

        config.strike?([rolls.first])
      end

      def spare_in_first_two?
        return false if rolls.length < 2

        rolls[0] + rolls[1] == config.max_pins
      end

      def exceeds_pin_limit?
        rolls.sum > config.max_pins
      end

      # Validation helpers
      def ensure_valid_second_roll_after_strike!
        return if rolls[1].between?(0, config.max_pins)

        raise ArgumentError, 'Invalid second roll after strike in tenth frame'
      end

      def ensure_valid_third_roll_after_spare!
        return if rolls[2].between?(0, config.max_pins)

        raise ArgumentError, 'Invalid third roll after spare in tenth frame'
      end

      def ensure_valid_strike_combination!
        second_roll = rolls[1]
        third_roll = rolls[2]

        # If second roll is a strike, third can be anything
        return if second_roll >= config.strike_threshold

        # If second roll is not a strike, second + third cannot exceed max pins
        return if second_roll + third_roll <= config.max_pins

        raise ArgumentError, 'Invalid roll combination in tenth frame after strike'
      end
    end
  end
end
