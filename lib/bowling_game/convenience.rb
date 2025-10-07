# frozen_string_literal: true

module BowlingGame
  # Convenience class for easy scoring with array input format
  class Convenience
    # Calculate bowling score from array of frames (ten-pin by default)
    # @param frames_data [Array<Array<Integer>>] Array of frame data
    # @param type [Symbol] Optional bowling type (:ten_pin, :candlepin, :duckpin, :no_tap)
    # @return [Integer] Total game score
    # @example
    #   BowlingGame::Convenience.score([[5,3], [10], [4,6]]) #=> 38
    #   BowlingGame::Convenience.score([[5,3,2], [10,0,0]], type: :candlepin) #=> 20
    def self.score(frames_data, type: :ten_pin)
      validate_input!(frames_data)
      config = get_config(type)

      game = Game.new(config)
      frames_data.each { |frame_rolls| game.add_frame(frame_rolls) }
      game.score
    end

    # Convenience methods for backward compatibility
    def self.candlepin_score(frames_data)
      score(frames_data, type: :candlepin)
    end

    def self.duckpin_score(frames_data)
      score(frames_data, type: :duckpin)
    end

    def self.no_tap_score(frames_data)
      score(frames_data, type: :no_tap)
    end

    def self.create_game(frames_data, type: :ten_pin)
      validate_input!(frames_data)
      config = get_config(type)
      game = Game.new(config)
      frames_data.each { |frame_rolls| game.add_frame(frame_rolls) }
      game
    end

    def self.get_config(type)
      case type
      when :ten_pin then Config.ten_pin
      when :candlepin then Config.candlepin
      when :duckpin then Config.duckpin
      when :no_tap then Config.no_tap
      else
        raise ArgumentError, "Unsupported bowling type: #{type}"
      end
    end

    def self.validate_input!(frames_data)
      raise ArgumentError, 'Input must be an array' unless frames_data.is_a?(Array)
      raise ArgumentError, 'Input cannot be empty' if frames_data.empty?

      # NOTE: Frame count validation is done by Game class based on configuration

      frames_data.each_with_index do |frame_rolls, index|
        raise ArgumentError, "Frame #{index + 1} must be an array" unless frame_rolls.is_a?(Array)
      end
    end

    private_class_method :get_config, :validate_input!
  end
end
