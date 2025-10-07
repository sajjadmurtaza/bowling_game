# Bowling Game Scorer

A Ruby library that calculates bowling scores from frame data with both console and web interfaces.

## Features

- 🎳 **Multiple Bowling Types**: Ten-Pin, Candlepin, Duckpin, No-Tap
- 🖥️ **Web Interface**: Beautiful HTML interface for easy scoring
- 💻 **Console API**: Command-line and programmatic usage
- 🧪 **Well Tested**: Comprehensive test suite with 90%+ coverage
- 📚 **Well Documented**: Clear examples and documentation

## Installation

```bash
bundle install
```

## Usage

### Web Interface (Recommended)

Start the web server:
```bash
ruby app.rb
```

Then open your browser to: http://localhost:4567

### Console Usage

```ruby
require_relative 'lib/bowling_game'

# Simple scoring
score = BowlingGame::Convenience.score([[5,3], [10], [4,6]])
puts score  # => 38

# Different bowling types
candlepin_score = BowlingGame::Convenience.score([[5,3,2], [10,0,0]], type: :candlepin)
duckpin_score = BowlingGame::Convenience.score([[3,4,2], [10,0,0]], type: :duckpin)
no_tap_score = BowlingGame::Convenience.score([[5,3], [9], [4,6]], type: :no_tap)
```

### API Usage

```bash
# Calculate score via HTTP API
curl "http://localhost:4567/api/score?frames=[[5,3],[10],[4,6]]&type=ten_pin"

# Response: {"score":38,"bowling_type":"ten_pin","frames":[[5,3],[10],[4,6]]}
```

## Bowling Types

| Type | Max Pins | Rolls/Frame | Strike Threshold | Special Rules |
|------|----------|-------------|-----------------|---------------|
| **Ten-Pin** | 10 | 2 | 10 | Standard bowling |
| **Candlepin** | 10 | 3 | 10 | 3 rolls per frame |
| **Duckpin** | 10 | 3 | 10 | 3 rolls per frame |
| **No-Tap** | 10 | 2 | 9 | 9+ counts as strike |

## Examples

### Ten-Pin Bowling
```ruby
# Perfect game
perfect = Array.new(9) { [10] } + [[10, 10, 10]]
score = BowlingGame::Convenience.score(perfect)  # => 300

# All spares
spares = Array.new(9) { [5, 5] } + [[5, 5, 5]]
score = BowlingGame::Convenience.score(spares)  # => 150
```

### Candlepin Bowling
```ruby
# Candlepin with 3 rolls per frame
frames = [[5,3,2], [10,0,0], [4,6,0]]
score = BowlingGame::Convenience.score(frames, type: :candlepin)
```

### No-Tap Bowling
```ruby
# No-tap where 9+ counts as strike
frames = [[5,3], [9], [4,6]]
score = BowlingGame::Convenience.score(frames, type: :no_tap)
```

## Testing

```bash
# Run all tests
bundle exec rspec

# Run examples
ruby examples/test_all.rb

# Code quality
bundle exec rubocop
```

## Architecture

```
lib/bowling_game.rb              # Main entry point
├── game.rb                      # Game state management
├── bowling_scorer.rb            # Score calculation
├── config.rb                    # Configuration system
├── convenience.rb               # Simple interface
└── frame/
    ├── base.rb                  # Base frame class
    ├── regular.rb               # Regular frames
    ├── strike.rb                # Strike frames
    ├── spare.rb                 # Spare frames
    └── tenth.rb                 # Tenth frame (special rules)
```

## Web Interface Features

- 🎨 **Beautiful UI**: Modern, responsive design
- 🎯 **Interactive Scoring**: Easy frame input with validation
- 📊 **Score Breakdown**: Frame-by-frame score display
- 🎮 **Quick Examples**: Pre-loaded examples for each bowling type
- 📱 **Mobile Friendly**: Works on all devices

## API Endpoints

- `GET /` - Main web interface
- `POST /calculate` - Calculate score (web form)
- `GET /api/score` - Calculate score (API)
- `GET /health` - Health check

## Development

```bash
# Install dependencies
bundle install

# Run tests
bundle exec rspec

# Start web server
ruby app.rb

# Run examples
ruby examples/test_all.rb
```

## License

MIT License - feel free to use in your projects!