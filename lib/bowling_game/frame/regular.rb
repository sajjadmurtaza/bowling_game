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
        if rolls.length > config.max_rolls_per_frame
          raise ArgumentError,
                "Regular frame cannot have more than #{config.max_rolls_per_frame} rolls"
        end

        return unless rolls.sum > config.max_pins

        raise ArgumentError, "Cannot knock down more than #{config.max_pins} pins in regular frame"
      end
    end
  end
end
