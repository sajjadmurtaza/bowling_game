# frozen_string_literal: true

source 'https://rubygems.org'

# Specify Ruby version for consistency across environments
ruby '3.3.5'

# Core gems
gem 'rake', '~> 13.0'

# Web framework
gem 'sinatra', '~> 3.0'

# Development and testing
group :development, :test do
  gem 'rack-test', '~> 2.1'
  gem 'rspec', '~> 3.12'
  gem 'rubocop', '~> 1.50'
  gem 'rubocop-rspec', '~> 2.20'
  gem 'simplecov', '~> 0.22'
  gem 'yard', '~> 0.9'
end

# Development only
group :development do
  gem 'pry', '~> 0.14'
  gem 'reek', '~> 6.1'
end
