#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative 'lib/bowling_game'

def show_frame_info(frame, rolls)
  type = if frame.strike?
           'STRIKE'
         elsif frame.spare?
           'SPARE'
         else
           'REGULAR'
         end
  "#{rolls.inspect.ljust(15)} => #{type}"
end

def test_bowling_type(type_name, config)
  puts "\n#{'=' * 60}"
  puts "#{type_name} BOWLING"
  puts "Config: max_pins=#{config.max_pins}, max_rolls=#{config.max_rolls_per_frame}, strike_threshold=#{config.strike_threshold}"
  puts '=' * 60

  game = BowlingGame::Game.new(config)

  puts "\nValid Strike Frames:"
  strike_examples = case type_name
                    when 'TEN-PIN'
                      [[10]]  # Must be exactly 1 roll
                    when 'CANDLEPIN', 'DUCKPIN'
                      [[10], [10, 0], [10, 0, 0]]  # Can have up to 3 rolls
                    when 'NO-TAP'
                      [[9], [10]]  # 9 or 10 counts as strike
                    end

  strike_examples.each do |rolls|
    begin
      frame = BowlingGame::Frame::Strike.new(rolls, config)
      puts "  ✅ #{show_frame_info(frame, rolls)}"
    rescue ArgumentError => e
      puts "  ❌ #{rolls.inspect.ljust(15)} => ERROR: #{e.message}"
    end
  end

  puts "\nInvalid Strike Frames:"
  invalid_strikes = case type_name
                    when 'TEN-PIN'
                      [[10, 0], [9], []]  # Can't have extra rolls or less than 10
                    when 'CANDLEPIN', 'DUCKPIN'
                      [[10, 0, 0, 0], [9], []]  # Can't have 4+ rolls or less than 10
                    when 'NO-TAP'
                      [[8], []]  # Less than 9 doesn't count
                    end

  invalid_strikes.each do |rolls|
    begin
      frame = BowlingGame::Frame::Strike.new(rolls, config)
      puts "  ✅ #{show_frame_info(frame, rolls)} (Unexpected!)"
    rescue ArgumentError => e
      puts "  ❌ #{rolls.inspect.ljust(15)} => ERROR: #{e.message[0..50]}..."
    end
  end

  puts "\nValid Spare Frames:"
  spare_examples = case type_name
                   when 'TEN-PIN'
                     [[5, 5], [3, 7], [0, 10]]  # 2 rolls summing to 10
                   when 'CANDLEPIN', 'DUCKPIN', 'NO-TAP'
                     [[5, 5], [3, 3, 4], [2, 2, 6]]  # 2-3 rolls summing to 10
                   end

  spare_examples.each do |rolls|
    begin
      frame = BowlingGame::Frame::Spare.new(rolls, config)
      puts "  ✅ #{show_frame_info(frame, rolls)}"
    rescue ArgumentError => e
      puts "  ❌ #{rolls.inspect.ljust(15)} => ERROR: #{e.message}"
    end
  end

  puts "\nValid Regular Frames:"
  regular_examples = case type_name
                     when 'TEN-PIN'
                       [[5, 3], [0, 9], [7]]  # 1-2 rolls, less than 10 total
                     when 'CANDLEPIN', 'DUCKPIN', 'NO-TAP'
                       [[3, 3, 3], [2, 2], [5]]  # 1-3 rolls, less than 10 total
                     end

  regular_examples.each do |rolls|
    begin
      frame = BowlingGame::Frame::Regular.new(rolls, config)
      puts "  ✅ #{show_frame_info(frame, rolls)}"
    rescue ArgumentError => e
      puts "  ❌ #{rolls.inspect.ljust(15)} => ERROR: #{e.message}"
    end
  end

  puts "\nGame Creation (using add_frame which auto-detects type):"
  test_frames = case type_name
                when 'TEN-PIN'
                  [[10], [5, 5], [5, 3]]
                when 'CANDLEPIN', 'DUCKPIN'
                  [[10], [10, 0, 0], [3, 3, 4], [2, 2, 2]]
                when 'NO-TAP'
                  [[9], [10], [5, 5], [8]]
                end

  test_frames.each do |rolls|
    game = BowlingGame::Game.new(config)
    game.add_frame(rolls)
    frame = game.frames.first
    puts "  #{rolls.inspect.ljust(15)} => #{frame.class.name.split('::').last}"
  end
end

# Test all bowling types
test_bowling_type('TEN-PIN', BowlingGame::Config.ten_pin)
test_bowling_type('CANDLEPIN', BowlingGame::Config.candlepin)
test_bowling_type('DUCKPIN', BowlingGame::Config.duckpin)
test_bowling_type('NO-TAP', BowlingGame::Config.no_tap)

# Score calculation examples
puts "\n#{'=' * 60}"
puts "SCORE CALCULATION EXAMPLES"
puts '=' * 60

examples = [
  { type: :ten_pin, frames: [[10], [5, 5], [3, 0]], name: 'Ten-pin' },
  { type: :candlepin, frames: [[10, 0, 0], [3, 3, 4], [2, 2, 2]], name: 'Candlepin' },
  { type: :duckpin, frames: [[10], [5, 5], [3, 3, 3]], name: 'Duckpin' },
  { type: :no_tap, frames: [[9], [5, 5], [8]], name: 'No-tap (9 is strike)' }
]

examples.each do |ex|
  score = BowlingGame::Convenience.score(ex[:frames], type: ex[:type])
  puts "\n#{ex[:name]}:"
  puts "  Frames: #{ex[:frames].inspect}"
  puts "  Score:  #{score}"

  # Show frame-by-frame breakdown
  game = BowlingGame::Convenience.create_game(ex[:frames], type: ex[:type])
  scorer = BowlingGame::BowlingScorer.new(game.frames, game.config)
  breakdown = scorer.calculate_breakdown

  puts "  Breakdown:"
  breakdown.each_with_index do |frame_data, i|
    puts "    Frame #{i + 1}: #{frame_data[:rolls].inspect.ljust(12)} " \
         "#{frame_data[:type].ljust(8)} base=#{frame_data[:base_score]} " \
         "bonus=#{frame_data[:bonus_score]} cumulative=#{frame_data[:cumulative_score]}"
  end
end

puts "\n#{'=' * 60}"
puts "TENTH FRAME EXAMPLES"
puts '=' * 60

tenth_examples = [
  { type: :ten_pin, rolls: [10, 10, 10], desc: 'Ten-pin: 3 strikes' },
  { type: :ten_pin, rolls: [5, 5, 10], desc: 'Ten-pin: spare then strike' },
  { type: :ten_pin, rolls: [3, 4], desc: 'Ten-pin: regular (no bonus roll)' },
  { type: :candlepin, rolls: [10, 5, 5], desc: 'Candlepin: strike then 2 rolls' },
  { type: :candlepin, rolls: [3, 3, 4, 5], desc: 'Candlepin: spare then bonus' },
  { type: :no_tap, rolls: [9, 10, 10], desc: 'No-tap: 9 counts as strike' }
]

tenth_examples.each do |ex|
  config = case ex[:type]
           when :ten_pin then BowlingGame::Config.ten_pin
           when :candlepin then BowlingGame::Config.candlepin
           when :duckpin then BowlingGame::Config.duckpin
           when :no_tap then BowlingGame::Config.no_tap
           end

  begin
    frame = BowlingGame::Frame::Tenth.new(ex[:rolls], config)
    type = if frame.strike?
             'STRIKE'
           elsif frame.spare?
             'SPARE'
           else
             'REGULAR'
           end
    puts "  ✅ #{ex[:desc]}"
    puts "     #{ex[:rolls].inspect} => #{type}, score=#{frame.base_score}"
  rescue ArgumentError => e
    puts "  ❌ #{ex[:desc]}"
    puts "     #{ex[:rolls].inspect} => ERROR: #{e.message}"
  end
end