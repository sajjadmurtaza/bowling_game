# frozen_string_literal: true

require_relative 'base'

module BowlingGame
  module Frame
    # Regular frame (no strike or spare)
    class Regular < Base
      def initialize(rolls)
        super
        validate_rolls!
      end

      private

      def validate_rolls!
        raise ArgumentError, 'Regular frame cannot have more than 2 rolls' if rolls.length > 2

        return unless rolls.sum > MAX_PINS

        raise ArgumentError, 'Cannot knock down more than 10 pins in regular frame'
      end
    end
  end
end
