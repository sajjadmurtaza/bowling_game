#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../lib/bowling_game'

puts '🎳 Improved Bowling Game - Simple & Readable!'
puts '=' * 50

# 1. Basic ten-pin bowling
puts "\n1. 📍 TEN-PIN BOWLING"
puts '   Input: [[5,3], [10], [4,6]]'
result = BowlingGame::Convenience.score([[5, 3], [10], [4, 6]])
puts "   Score: #{result} points"

# 2. Candlepin with 3-roll spares
puts "\n2. 🎯 CANDLEPIN BOWLING (3-roll spares)"
puts '   Input: [[3,3,4], [10,0,0], [4,6,0]] (3-roll spare, strike, 3-roll spare)'
result = BowlingGame::Convenience.score([[3, 3, 4], [10, 0, 0], [4, 6, 0]], type: :candlepin)
puts "   Score: #{result} points"

# 3. No-tap bowling (9 counts as strike)
puts "\n3. ⚡ NO-TAP BOWLING (9 pins = strike)"
puts '   Input: [[5,3], [9], [4,6]] (regular, no-tap strike, spare)'
result = BowlingGame::Convenience.score([[5, 3], [9], [4, 6]], type: :no_tap)
puts "   Score: #{result} points"

# 4. Demonstrate improved error messages
puts "\n4. 💬 IMPROVED ERROR MESSAGES"
puts "   Let's see what happens with bad input:"

begin
  BowlingGame::Convenience.score([[5, 3], [15]])
rescue ArgumentError => e
  puts "   ❌ Error: #{e.message}"
end

begin
  BowlingGame::Convenience.score([[5, 3], [4, 6, 2]])
rescue ArgumentError => e
  puts "   ❌ Error: #{e.message}"
end

begin
  BowlingGame::Convenience.score('not an array')
rescue ArgumentError => e
  puts "   ❌ Error: #{e.message}"
end

# 5. Simple API examples
puts "\n5. 🎯 SIMPLE API"
puts "   All bowling types with minimal code:"

puts "\n6. 📖 CLEAR DOCUMENTATION"
puts '   Every method now has clear examples:'
puts '   # Ten-pin bowling'
puts '   BowlingGame::Convenience.score([[5,3], [10], [4,6]])  # => 38'
puts ''
puts '   # Candlepin with 3-roll spares'
puts '   BowlingGame::Convenience.score([[3,3,4], [5,2,0]], type: :candlepin)  # => 25'
puts ''
puts '   # No-tap bowling (9 pins = strike)'
puts '   BowlingGame::Convenience.score([[5,3], [9]], type: :no_tap)  # => 27'

puts "\n#{'=' * 50}"
puts '✨ Code is now SIMPLE, READABLE, and USER-FRIENDLY! ✨'
