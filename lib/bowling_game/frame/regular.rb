# frozen_string_literal: true

require_relative 'base'

module BowlingGame
  module Frame
    # Regular frame (no strike or spare)
    class Regular < Base
      def initialize(rolls, config = nil)
        super
        validate_rolls!
      end

      private

      def validate_rolls!
        ensure_valid_roll_count!
        ensure_valid_pin_total!
      end

      def ensure_valid_roll_count!
        return if rolls.length <= config.max_rolls_per_frame

        raise ArgumentError, "Regular frame: too many rolls (max: #{config.max_rolls_per_frame})"
      end

      def ensure_valid_pin_total!
        return if rolls.sum <= config.max_pins

        raise ArgumentError, "Regular frame: too many pins (max: #{config.max_pins})"
      end
    end
  end
end
