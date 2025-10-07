#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../lib/bowling_game'

puts '🦆 Duckpin Bowling Example'
puts '=' * 30

# Example duckpin game
frames = [
  [3, 4, 2],    # Frame 1: Regular (9 points)
  [10, 0, 0],   # Frame 2: Strike (10 + next 2 rolls)
  [5, 5, 0],    # Frame 3: Spare (10 + next 1 roll)
  [7, 1, 0],    # Frame 4: Regular (8 points, gives bonuses to frames 2 & 3)
  [2, 4, 3],    # Frame 5: Regular (9 points)
  [6, 4, 0],    # Frame 6: Spare (10 + next 1 roll)
  [8, 1, 0],    # Frame 7: Regular (9 points, gives bonus to frame 6)
  [4, 3, 2],    # Frame 8: Regular (9 points)
  [10, 0, 0],   # Frame 9: Strike (10 + next 2 rolls)
  [6, 4, 7]     # Frame 10: Spare + extra roll (17 points, gives bonus to frame 9)
]

puts 'Game frames:'
frames.each_with_index do |frame, i|
  frame_num = i + 1
  total = frame.sum
  type = if frame[0] == 10
           'Strike'
         elsif frame.sum == 10
           'Spare'
         else
           'Regular'
         end
  puts "  Frame #{frame_num}: #{frame.inspect} = #{total} pins (#{type})"
end

# Calculate score
total_score = BowlingGame::Convenience.duckpin_score(frames)
puts "\n🎯 Total Score: #{total_score} points"

# Show step-by-step calculation
puts "\nDetailed Scoring:"
game = BowlingGame::Convenience.create_game(frames, type: :duckpin)

running_total = 0
frames.each_with_index do |frame_data, i|
  frame = game.frames[i]
  frame_score = frame.base_score

  # Add bonus calculation explanation
  if frame.strike?
    if i < 8  # Not 9th frame
      next_frame = frames[i + 1]
      next_two = next_frame[0..1]
      bonus = next_two.sum
      frame_score += bonus
      puts "  Frame #{i + 1}: #{frame_data.inspect} = #{frame.base_score} + #{bonus} (strike bonus) = #{frame_score}"
    else
      puts "  Frame #{i + 1}: #{frame_data.inspect} = #{frame.base_score} (strike, no bonus)"
    end
  elsif frame.spare?
    if i < 9  # Not 10th frame
      next_roll = frames[i + 1][0]
      frame_score += next_roll
      puts "  Frame #{i + 1}: #{frame_data.inspect} = #{frame.base_score} + #{next_roll} (spare bonus) = #{frame_score}"
    else
      puts "  Frame #{i + 1}: #{frame_data.inspect} = #{frame.base_score} (spare, no bonus)"
    end
  else
    puts "  Frame #{i + 1}: #{frame_data.inspect} = #{frame_score} (regular)"
  end

  running_total += frame_score
end

puts "\n✅ Final Score: #{total_score} points"
puts "\nDuckpin bowling: Up to 3 rolls per frame, same scoring as ten-pin! 🎳"
