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
        validate_roll_count!

        case rolls.length
        when 1 then validate_single_roll!
        when 2 then validate_two_rolls!
        when 3 then validate_three_rolls!
        end
      end

      def validate_roll_count!
        raise ArgumentError, 'Tenth frame must have 1-3 rolls' unless rolls.length.between?(1, 3)
      end

      def validate_single_roll!
        return unless rolls.first >= config.strike_threshold

        raise ArgumentError, "Tenth frame with one roll must be less than #{config.strike_threshold} (incomplete)"
      end

      def validate_two_rolls!
        if strike_in_first_roll?
          validate_second_roll_after_strike!
        elsif rolls.sum > config.max_pins
          raise ArgumentError, "First two rolls cannot exceed #{config.max_pins} pins in tenth frame"
        end
      end

      def validate_three_rolls!
        if strike_in_first_roll?
          validate_tenth_frame_after_strike!
        elsif spare_in_first_two_rolls?
          validate_third_roll_after_spare!
        else
          raise ArgumentError, 'Tenth frame can only have 3 rolls after strike or spare'
        end
      end

      def validate_second_roll_after_strike!
        return if rolls[1].between?(0, config.max_pins)

        raise ArgumentError, 'Invalid second roll after strike in tenth frame'
      end

      def validate_third_roll_after_spare!
        return if rolls[2].between?(0, config.max_pins)

        raise ArgumentError, 'Invalid third roll after spare in tenth frame'
      end

      def validate_tenth_frame_after_strike!
        second_roll = rolls[1]
        third_roll = rolls[2]

        # If second roll is a strike, third can be anything
        return if second_roll >= config.strike_threshold

        # If second roll is not a strike, second + third cannot exceed max pins
        # unless third roll is after a spare (second + third == max_pins)
        return unless second_roll + third_roll > config.max_pins

        raise ArgumentError, 'Invalid roll combination in tenth frame after strike'
      end

      def strike_in_first_roll?
        return false if rolls.empty?

        config.strike?([rolls.first])
      end

      def spare_in_first_two_rolls?
        return false if rolls.length < 2

        rolls[0] + rolls[1] == config.max_pins
      end
    end
  end
end
