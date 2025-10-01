# frozen_string_literal: true

module BowlingGame
  # Simple configuration for different bowling types
  class Config
    attr_reader :max_frames, :max_pins, :max_rolls_per_frame, :strike_threshold

    def initialize(max_frames: 10, max_pins: 10, max_rolls_per_frame: 2, strike_threshold: nil)
      @max_frames = max_frames
      @max_pins = max_pins
      @max_rolls_per_frame = max_rolls_per_frame
      @strike_threshold = strike_threshold || max_pins
    end

    # Common bowling types
    def self.ten_pin
      new
    end

    # Covers both candlepin and duckpin
    def self.three_roll
      new(max_rolls_per_frame: 3)
    end

    def self.candlepin
      three_roll
    end

    def self.duckpin
      three_roll
    end

    def self.no_tap
      new(strike_threshold: 9)
    end

    # Simple checks
    def strike?(rolls)
      return false if rolls.empty?

      rolls.first >= strike_threshold
    end

    def spare?(rolls)
      !strike?(rolls) && valid_roll_count?(rolls) && spare_total?(rolls)
    end

    def spare_total?(rolls)
      rolls.sum == max_pins
    end

    def valid_roll_count?(rolls)
      rolls.length <= max_rolls_per_frame
    end
  end
end
