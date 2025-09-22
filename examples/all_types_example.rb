#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../lib/bowling_game'

puts '🎳 All Bowling Game Types Example'
puts '=' * 40

# 1. TEN-PIN BOWLING (Standard)
puts "\n1️⃣  TEN-PIN BOWLING"
ten_pin_frames = [[5, 3], [10], [4, 6], [7, 2], [10], [3, 7], [9, 1], [10], [6, 2], [8, 2, 5]]
result = BowlingGame::Convenience.score(ten_pin_frames, type: :ten_pin)
puts "Frames: #{ten_pin_frames.inspect}"
puts "Score:  #{result} points"
puts 'Usage:  BowlingGame::Convenience.score(frames, type: :ten_pin)'

# 2. CANDLEPIN BOWLING
puts "\n2️⃣  CANDLEPIN BOWLING"
candlepin_frames = [[5, 3, 2], [10, 0, 0], [4, 6, 0], [7, 2, 1], [3, 4, 3], [2, 5, 2], [6, 3, 1], [8, 2, 0], [4, 4, 2],
                    [7, 3, 0]]
result = BowlingGame::Convenience.score(candlepin_frames, type: :candlepin)
puts "Frames: #{candlepin_frames.inspect}"
puts "Score:  #{result} points"
puts 'Usage:  BowlingGame::Convenience.score(frames, type: :candlepin)'

# 3. DUCKPIN BOWLING
puts "\n3️⃣  DUCKPIN BOWLING"
duckpin_frames = [[3, 4, 2], [10, 0, 0], [5, 5, 0], [6, 2, 1], [4, 6, 0], [7, 1, 0], [8, 1, 1], [2, 4, 3], [10, 0, 0],
                  [6, 4, 2]]
result = BowlingGame::Convenience.score(duckpin_frames, type: :duckpin)
puts "Frames: #{duckpin_frames.inspect}"
puts "Score:  #{result} points"
puts 'Usage:  BowlingGame::Convenience.score(frames, type: :duckpin)'

# 4. NO-TAP BOWLING
puts "\n4️⃣  NO-TAP BOWLING"
no_tap_frames = [[5, 3], [9], [4, 6], [7, 2], [9], [3, 7], [8, 1], [9], [6, 2], [9, 0, 5]]
result = BowlingGame::Convenience.score(no_tap_frames, type: :no_tap)
puts "Frames: #{no_tap_frames.inspect}"
puts "Score:  #{result} points"
puts 'Usage:  BowlingGame::Convenience.score(frames, type: :no_tap)'

# COMPARISON TABLE
puts "\n#{'=' * 40}"
puts '📊 COMPARISON TABLE'
puts '=' * 40

types = [
  { name: 'Ten-Pin', type: :ten_pin, frames: [[5, 3], [10], [4, 6]] },
  { name: 'Candlepin', type: :candlepin, frames: [[5, 3, 2], [10, 0, 0], [4, 6, 0]] },
  { name: 'Duckpin', type: :duckpin, frames: [[3, 4, 2], [10, 0, 0], [5, 5, 0]] },
  { name: 'No-Tap', type: :no_tap, frames: [[5, 3], [9], [4, 6]] }
]

types.each do |bowling_type|
  score = BowlingGame::Convenience.score(bowling_type[:frames], type: bowling_type[:type])
  puts format('%-10s | %-25s | %3d pts',
              bowling_type[:name],
              bowling_type[:frames].inspect,
              score)
end

# PERFECT GAMES
puts "\n#{'=' * 40}"
puts '🏆 PERFECT GAMES'
puts '=' * 40

perfect_games = [
  {
    name: 'Ten-Pin Perfect',
    type: :ten_pin,
    frames: Array.new(9) { [10] } + [[10, 10, 10]],
    expected: 300
  },
  {
    name: 'Candlepin Perfect',
    type: :candlepin,
    frames: Array.new(9) { [10, 0, 0] } + [[10, 10, 10]],
    expected: 300
  },
  {
    name: 'Duckpin Perfect',
    type: :duckpin,
    frames: Array.new(9) { [10, 0, 0] } + [[10, 10, 10]],
    expected: 300
  },
  {
    name: 'No-Tap Perfect',
    type: :no_tap,
    frames: Array.new(9) { [9] } + [[9, 9, 9]],
    expected: 270
  }
]

perfect_games.each do |perfect|
  score = BowlingGame::Convenience.score(perfect[:frames], type: perfect[:type])
  status = score == perfect[:expected] ? '✅' : '❌'
  puts format('%-18s | %3d pts | %s', perfect[:name], score, status)
end

# CONVENIENCE METHODS
puts "\n#{'=' * 40}"
puts '🚀 CONVENIENCE METHODS'
puts '=' * 40

puts '# Alternative usage methods:'
puts 'BowlingGame::Convenience.score(frames, type: :ten_pin)     # Explicit'
puts 'BowlingGame::Convenience.score(frames)                    # Default ten-pin'
puts 'BowlingGame::Convenience.candlepin_score(frames)          # Candlepin shortcut'
puts 'BowlingGame::Convenience.duckpin_score(frames)            # Duckpin shortcut'
puts 'BowlingGame::Convenience.no_tap_score(frames)             # No-tap shortcut'

puts "\n🎯 All bowling variations supported with minimal code changes!"
