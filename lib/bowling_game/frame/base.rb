# frozen_string_literal: true

module BowlingGame
  module Frame
    # Base class for all frame types
    # Follows Open/Closed Principle - open for extension, closed for modification
    class Base
      attr_reader :rolls, :config

      def initialize(rolls, config = nil)
        @rolls = rolls.freeze
        @config = config || Config.ten_pin
      end

      # Calculate base score for this frame (sum of pins knocked down)
      # @return [Integer] Base score
      def base_score
        rolls.sum
      end

      # Check if this frame is a strike
      # @return [Boolean] True if strike
      def strike?
        false
      end

      # Check if this frame is a spare
      # @return [Boolean] True if spare
      def spare?
        false
      end

      # Get bonus multiplier for scoring
      # @return [Integer] Multiplier for bonus calculations
      def bonus_multiplier
        0
      end

      # Get pins available for bonus calculation
      # @param count [Integer] Number of pins needed for bonus
      # @return [Array<Integer>] Pins for bonus calculation
      def bonus_pins(count = 2)
        rolls.take(count)
      end
    end
  end
end
