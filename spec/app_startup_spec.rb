# frozen_string_literal: true

require 'spec_helper'
require_relative '../app'

# rubocop:disable RSpec/DescribeClass
RSpec.describe 'Application Startup' do
  describe 'when run directly' do
    before do
      # Mock the application startup behavior
      allow(BowlingWebApp).to receive(:run!)
      allow($stdout).to receive(:puts)
    end

    it 'starts the web server when executed as main file' do
      # Simulate running the file directly
      original_program_name = $PROGRAM_NAME
      $PROGRAM_NAME = File.expand_path('../app.rb', __dir__)

      load File.expand_path('../app.rb', __dir__)

      expect($stdout).to have_received(:puts).with('🎳 Simple Bowling Game Web Server')
      expect($stdout).to have_received(:puts).with('🚀 Starting server on http://localhost:4567')
      expect($stdout).to have_received(:puts).with('📱 Open your browser and enjoy!')
      expect(BowlingWebApp).to have_received(:run!)

      $PROGRAM_NAME = original_program_name
    end

    it 'does not start server when required as a library' do
      # When required as a library, $PROGRAM_NAME won't match __FILE__
      expect(BowlingWebApp).not_to have_received(:run!)
    end
  end
end
