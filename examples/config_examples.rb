#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../lib/bowling_game'

puts '🎛️  Configuration Examples'
puts '=' * 30

# 1. Different ways to create configurations
puts "\n1. Configuration Creation:"

configs = {
  ten_pin: BowlingGame::Config.ten_pin,
  candlepin: BowlingGame::Config.candlepin,
  duckpin: BowlingGame::Config.duckpin,
  no_tap: BowlingGame::Config.no_tap
}

configs.each do |name, config|
  puts "  #{name.to_s.capitalize}:"
  puts "    Max frames: #{config.max_frames}"
  puts "    Max pins: #{config.max_pins}"
  puts "    Max rolls per frame: #{config.max_rolls_per_frame}"
  puts "    Strike threshold: #{config.strike_threshold}"
  puts
end

# 2. Custom configuration
puts '2. Custom Configuration:'
custom_config = BowlingGame::Config.new(
  max_frames: 8,
  max_pins: 12,
  max_rolls_per_frame: 4,
  strike_threshold: 8
)

puts '  Custom 8-frame game with 12 pins:'
puts "    Max frames: #{custom_config.max_frames}"
puts "    Max pins: #{custom_config.max_pins}"
puts "    Max rolls per frame: #{custom_config.max_rolls_per_frame}"
puts "    Strike threshold: #{custom_config.strike_threshold}"

# 3. Configuration methods
puts "\n3. Configuration Helper Methods:"

test_rolls = [
  [10],      # Strike candidate
  [9],       # No-tap strike candidate
  [5, 5],    # Spare candidate
  [3, 4, 3], # Candlepin spare candidate
  [7, 2]     # Regular frame
]

configs.each do |name, config|
  puts "  #{name.to_s.capitalize} evaluation:"
  test_rolls.each do |rolls|
    strike = config.strike?(rolls) ? '✅ Strike' : '❌'
    spare = config.spare?(rolls) ? '✅ Spare' : '❌'
    puts "    #{rolls.inspect}: #{strike} | #{spare}"
  end
  puts
end

# 4. Using configurations with games
puts '4. Using Configurations with Games:'

sample_frames = [[3, 4, 2], [10, 0, 0], [5, 5, 0]]

configs.each do |name, config|
  game = BowlingGame::Game.new(config)

  begin
    sample_frames.each { |frame| game.add_frame(frame) }
    score = game.score
    puts "  #{name.to_s.capitalize}: #{sample_frames.inspect} => #{score} points"
  rescue StandardError => e
    puts "  #{name.to_s.capitalize}: #{e.message}"
  end
end

puts "\n#{'=' * 30}"
puts '🎯 Configuration system allows infinite bowling variations!'
