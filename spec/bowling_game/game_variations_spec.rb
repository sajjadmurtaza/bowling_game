# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BowlingGame::Game, 'with different configurations' do
  describe '#initialize' do
    it 'uses ten-pin config by default' do
      game = described_class.new
      expect(game.config).to be_a(BowlingGame::Config)
      expect(game.config.max_rolls_per_frame).to eq(2)
      expect(game.config.strike_threshold).to eq(10)
    end

    it 'accepts custom config' do
      config = BowlingGame::Config.candlepin
      game = described_class.new(config)
      expect(game.config).to eq(config)
      expect(game.config.max_rolls_per_frame).to eq(3)
    end
  end

  describe '#add_frame' do
    context 'with candlepin config' do
      let(:game) { described_class.new(BowlingGame::Config.candlepin) }

      it 'accepts 3-roll frames' do
        expect { game.add_frame([3, 4, 2]) }.not_to raise_error
        expect(game.frames.first.rolls).to eq([3, 4, 2])
      end

      it 'accepts 3-roll spares' do
        expect { game.add_frame([3, 3, 4]) }.not_to raise_error
        expect(game.frames.first).to be_spare
      end

      it 'accepts strikes with additional rolls' do
        expect { game.add_frame([10, 0, 0]) }.not_to raise_error
        expect(game.frames.first).to be_strike
      end

      it 'rejects more than 3 rolls' do
        expect do
          game.add_frame([2, 2, 2, 2])
        end.to raise_error(ArgumentError, /can have at most 3 rolls/)
      end
    end

    context 'with no-tap config' do
      let(:game) { described_class.new(BowlingGame::Config.no_tap) }

      it 'creates strike frame for 9 pins' do
        game.add_frame([9])
        expect(game.frames.first).to be_strike
      end

      it 'creates strike frame for 10 pins' do
        game.add_frame([10])
        expect(game.frames.first).to be_strike
      end

      it 'creates regular frame for 8 pins' do
        game.add_frame([8])
        expect(game.frames.first).not_to be_strike
        expect(game.frames.first).not_to be_spare
      end
    end

    context 'with custom config' do
      let(:config) do
        BowlingGame::Config.new(
          max_frames: 8,
          max_pins: 12,
          max_rolls_per_frame: 4,
          strike_threshold: 8
        )
      end
      let(:game) { described_class.new(config) }

      it 'respects custom strike threshold' do
        game.add_frame([8])
        expect(game.frames.first).to be_strike
      end

      it 'respects custom max pins' do
        expect { game.add_frame([6, 6]) }.not_to raise_error
        expect(game.frames.first.rolls).to eq([6, 6])
      end

      it 'respects custom max rolls per frame' do
        expect { game.add_frame([3, 3, 3, 3]) }.not_to raise_error
        expect(game.frames.first.rolls).to eq([3, 3, 3, 3])
      end

      it 'rejects exceeding max pins' do
        expect do
          game.add_frame([7, 7])
        end.to raise_error(ArgumentError, /Cannot knock down more than 12 pins in a frame/)
      end
    end
  end

  describe '#complete?' do
    context 'with custom frame count' do
      let(:config) { BowlingGame::Config.new(max_frames: 5) }
      let(:game) { described_class.new(config) }

      it 'returns true when custom max frames reached' do
        5.times { game.add_frame([5, 3]) }
        expect(game).to be_complete
      end

      it 'returns false when under custom max frames' do
        4.times { game.add_frame([5, 3]) }
        expect(game).not_to be_complete
      end
    end
  end

  describe '#score' do
    context 'with candlepin config' do
      let(:game) { described_class.new(BowlingGame::Config.candlepin) }

      it 'calculates score correctly for 3-roll frames' do
        game.add_frame([3, 4, 2])  # 9
        game.add_frame([10, 0, 0]) # Strike: 10 + 5 + 5 = 20
        game.add_frame([5, 5, 0])  # Spare: 10 + 0 = 10

        expect(game.score).to eq(39)
      end
    end

    context 'with no-tap config' do
      let(:game) { described_class.new(BowlingGame::Config.no_tap) }

      it 'calculates score correctly with no-tap strikes' do
        game.add_frame([5, 3])  # 8
        game.add_frame([9])     # No-tap strike: 9 + 4 + 6 = 19
        game.add_frame([4, 6])  # Spare: 10 + 0 = 10

        expect(game.score).to eq(37)
      end
    end
  end

  describe 'validation messages' do
    context 'with ten-pin config' do
      let(:game) { described_class.new(BowlingGame::Config.ten_pin) }

      it 'uses backward compatible error messages' do
        expect do
          game.add_frame([1, 2, 3])
        end.to raise_error(ArgumentError, 'Regular frames can have at most 2 rolls')
      end
    end

    context 'with candlepin config' do
      let(:game) { described_class.new(BowlingGame::Config.candlepin) }

      it 'uses dynamic error messages' do
        expect do
          game.add_frame([1, 2, 3, 4])
        end.to raise_error(ArgumentError, 'Regular frames can have at most 3 rolls')
      end
    end
  end
end
