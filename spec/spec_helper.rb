# frozen_string_literal: true

require 'simplecov'
SimpleCov.start do
  add_filter '/spec/'
  add_group 'Library', 'lib'
  minimum_coverage 90
  track_files 'lib/**/*.rb'

  at_exit do
    SimpleCov.result.format!
    coverage_percent = SimpleCov.result.covered_percent
    puts "\nCoverage: #{format('%.2f', coverage_percent)}%"

    # Show uncovered lines
    SimpleCov.result.files.each do |file|
      next if (file.covered_percent - 100.0).abs < 0.0001

      puts "\n#{file.filename}:"
      puts "  Coverage: #{format('%.2f', file.covered_percent)}%"
      file.lines.each do |line|
        next if line.covered?

        puts "  Line #{line.number}: #{line.source.strip}"
      end
    end
  end
end

require_relative '../lib/bowling_game'

# Custom matcher for HTTP status
RSpec::Matchers.define :have_http_status do |expected|
  match do |response|
    status_code = case expected
                  when :ok then 200
                  when :not_found then 404
                  when :bad_request then 400
                  else expected
                  end
    response.status == status_code
  end

  failure_message do |response|
    "expected response to have status #{expected} but got #{response.status}"
  end
end

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = '.rspec_status'

  # Disable RSpec exposing methods globally on Module and main
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  # Use color output
  config.color = true

  # Use documentation format for better readability
  config.default_formatter = 'doc' if config.files_to_run.one?

  # Show the slowest examples
  config.profile_examples = 5

  # Run specs in random order to surface order dependencies
  config.order = :random
  Kernel.srand config.seed
end
