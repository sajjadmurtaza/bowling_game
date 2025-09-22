# frozen_string_literal: true

module BowlingGame
  # Main class responsible for managing a bowling game and calculating the total score
  # Follows Single Responsibility Principle - only manages game state and delegates scoring
  class Game
    attr_reader :frames, :current_frame_index, :config

    def initialize(config = nil)
      @config = config || Config.ten_pin
      @frames = []
      @current_frame_index = 0
    end

    # Add a frame to the game
    # @param rolls [Array<Integer>] Array of pin counts for this frame
    # @return [self] Returns self for method chaining
    def add_frame(rolls)
      validate_frame_input!(rolls)
      validate_game_not_complete!

      frame = create_frame(rolls)
      @frames << frame
      @current_frame_index += 1

      self
    end

    # Calculate and return the total score for the game
    # @return [Integer] Total score
    def score
      BowlingScorer.new(frames.dup, config).calculate
    end

    # Check if the game is complete
    # @return [Boolean] True if all frames have been played
    def complete?
      frames.length == config.max_frames
    end

    # Get the current frame number (1-indexed for display)
    # @return [Integer] Current frame number
    def current_frame
      current_frame_index + 1
    end

    private

    # Create appropriate frame type based on frame number and rolls
    def create_frame(rolls)
      if tenth_frame?
        Frame::Tenth.new(rolls, config)
      elsif config.strike?(rolls)
        Frame::Strike.new(rolls, config)
      elsif config.spare?(rolls)
        Frame::Spare.new(rolls, config)
      else
        Frame::Regular.new(rolls, config)
      end
    end

    def tenth_frame?
      current_frame_index == config.max_frames - 1
    end

    def validate_frame_input!(rolls)
      raise ArgumentError, 'Rolls must be an array' unless rolls.is_a?(Array)
      raise ArgumentError, 'Rolls cannot be empty' if rolls.empty?

      # Check each roll is valid
      rolls.each do |roll|
        raise ArgumentError, 'Invalid pin count' unless roll.is_a?(Integer) && roll >= 0 && roll <= config.max_pins
      end

      # Skip detailed validation for tenth frame
      return if tenth_frame?

      # Simple validation for regular frames
      if rolls.length > config.max_rolls_per_frame
        raise ArgumentError, "Regular frames can have at most #{config.max_rolls_per_frame} rolls"
      end

      # Check total pins don't exceed maximum (unless it's a strike)
      return unless rolls.length >= 2 && !config.strike?(rolls) && rolls.sum > config.max_pins

      raise ArgumentError, "Cannot knock down more than #{config.max_pins} pins in a frame"
    end

    # Validate that game is not already complete
    # @raise [StandardError] If game is already complete
    def validate_game_not_complete!
      raise StandardError, 'Game is already complete' if complete?
    end
  end
end
