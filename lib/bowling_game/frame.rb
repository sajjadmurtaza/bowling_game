# frozen_string_literal: true

# Require all frame classes
require_relative 'frame/base'
require_relative 'frame/regular'
require_relative 'frame/strike'
require_relative 'frame/spare'
require_relative 'frame/tenth'

module BowlingGame
  module Frame
    # This module now contains all frame classes loaded from separate files:
    # - Base: Base class for all frame types
    # - Regular: Regular frame (no strike or spare)
    # - Strike: Strike frame (10 pins in first roll)
    # - Spare: Spare frame (10 pins in two rolls)
    # - Tenth: Tenth frame (special rules for strikes and spares)
  end
end
