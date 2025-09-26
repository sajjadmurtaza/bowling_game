# frozen_string_literal: true

require 'sinatra'
require 'json'
require_relative 'lib/bowling_game'

class BowlingWebApp < Sinatra::Base
  set :public_folder, 'public'
  set :port, 4567
  set :bind, '0.0.0.0'

  # Main web interface
  get '/' do
    send_file File.join(settings.public_folder, 'index.html')
  end

  # Calculate bowling score
  get '/api/score' do
    content_type :json

    begin
      bowling_type = (params['type'] || 'ten_pin').to_sym
      frames_data = JSON.parse(params['frames'])

      # Validate input
      return { error: 'No frames provided' }.to_json if frames_data.empty?

      # Calculate score using the bowling game library
      score = BowlingGame::Convenience.score(frames_data, type: bowling_type)

      # Calculate frame-by-frame breakdown
      breakdown = calculate_breakdown(frames_data, bowling_type)

      {
        score: score,
        breakdown: breakdown,
        bowling_type: bowling_type,
        frames_count: frames_data.length,
        timestamp: Time.now.iso8601
      }.to_json
    rescue ArgumentError => e
      { error: e.message }.to_json
    rescue JSON::ParserError
      { error: 'Invalid frame data format' }.to_json
    rescue StandardError => e
      { error: "Calculation error: #{e.message}" }.to_json
    end
  end

  # API documentation
  get '/api/docs' do
    content_type :json

    {
      title: 'Bowling Game Scorer API',
      version: BowlingGame::VERSION,
      description: 'Simple bowling score calculation API',
      endpoints: {
        score: {
          method: 'GET',
          url: '/api/score',
          parameters: {
            frames: 'JSON array of frame data (required)',
            type: 'Bowling type: ten_pin, candlepin, duckpin, no_tap (optional, default: ten_pin)'
          },
          example: '/api/score?frames=[[5,3],[10],[4,6]]&type=ten_pin'
        }
      },
      bowling_types: {
        ten_pin: 'Standard ten-pin bowling (2 rolls per frame)',
        candlepin: 'Candlepin bowling (3 rolls per frame)',
        duckpin: 'Duckpin bowling (3 rolls per frame)',
        no_tap: 'No-tap bowling (9+ counts as strike)'
      }
    }.to_json
  end

  private

  def calculate_breakdown(frames_data, bowling_type)
    config = get_config(bowling_type)
    breakdown = []

    frames_data.each_with_index do |frame_rolls, index|
      base_score = frame_rolls.sum
      is_strike = config.strike?(frame_rolls)
      is_spare = !is_strike && frame_rolls.sum == config.max_pins

      if is_strike
        bonus = get_next_rolls(frames_data, index + 1, 2)
        breakdown << {
          frame: index + 1,
          rolls: frame_rolls,
          score: base_score + bonus.sum,
          type: 'strike'
        }
      elsif is_spare
        bonus = get_next_rolls(frames_data, index + 1, 1)
        breakdown << {
          frame: index + 1,
          rolls: frame_rolls,
          score: base_score + bonus.sum,
          type: 'spare'
        }
      else
        breakdown << {
          frame: index + 1,
          rolls: frame_rolls,
          score: base_score,
          type: 'regular'
        }
      end
    end

    breakdown
  end

  def get_next_rolls(all_frames, start_frame_index, count)
    rolls = []
    current_frame = start_frame_index

    while rolls.length < count && current_frame < all_frames.length
      frame_rolls = all_frames[current_frame]
      needed = count - rolls.length
      rolls.concat(frame_rolls.take(needed))
      current_frame += 1
    end

    rolls.take(count)
  end

  def get_config(bowling_type)
    case bowling_type
    when :ten_pin then BowlingGame::Config.ten_pin
    when :candlepin then BowlingGame::Config.candlepin
    when :duckpin then BowlingGame::Config.duckpin
    when :no_tap then BowlingGame::Config.no_tap
    else BowlingGame::Config.ten_pin
    end
  end
end

# Run the app
if __FILE__ == $PROGRAM_NAME
  puts '🎳 Simple Bowling Game Web Server'
  puts '=' * 40
  puts ''
  puts '🚀 Starting server on http://localhost:4567'
  puts '📱 Open your browser and enjoy!'
  puts ''
  puts 'Available endpoints:'
  puts '  • http://localhost:4567 - Web interface'
  puts '  • http://localhost:4567/api/score - Score calculation'
  puts '  • http://localhost:4567/api/docs - API documentation'
  puts ''
  puts 'Features:'
  puts '  ✅ GET-only API (KISS principle)'
  puts '  ✅ Professional Tailwind CSS design'
  puts '  ✅ Simple and clean'
  puts ''
  puts 'Press Ctrl+C to stop the server'
  puts ''

  BowlingWebApp.run!
end
