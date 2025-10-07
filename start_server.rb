#!/usr/bin/env ruby
# frozen_string_literal: true

# Professional Bowling Game Web Server
# Usage: ruby start_server.rb

require_relative 'app'

puts '🎳 Professional Bowling Game Web Server'
puts '=' * 50
puts ''
puts '🚀 Starting server on http://localhost:4567'
puts '📱 Open your browser and enjoy the professional interface!'
puts ''
puts '✨ Features:'
puts '  • Professional Tailwind CSS design'
puts '  • Separate CSS and JS files'
puts '  • No POST requests required'
puts '  • Responsive mobile-friendly interface'
puts '  • Real-time validation and feedback'
puts ''
puts '🌐 Available endpoints:'
puts '  • http://localhost:4567 - Professional web interface'
puts '  • http://localhost:4567/api/score - GET API endpoint'
puts '  • http://localhost:4567/api/docs - API documentation'
puts '  • http://localhost:4567/health - Health check'
puts ''
puts 'Press Ctrl+C to stop the server'
puts ''

# Start the server
BowlingWebApp.run!
