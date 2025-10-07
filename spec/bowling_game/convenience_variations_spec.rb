# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BowlingGame::Convenience, 'Bowling Variations' do
  describe '.score with different types' do
    context 'ten-pin bowling' do
      it 'calculates score correctly with explicit type' do
        frames = [[5, 3], [10], [4, 6]]
        expect(described_class.score(frames, type: :ten_pin)).to eq(38)
      end

      it 'calculates perfect game' do
        frames = Array.new(9) { [10] } + [[10, 10, 10]]
        expect(described_class.score(frames, type: :ten_pin)).to eq(300)
      end

      it 'maintains backward compatibility without type parameter' do
        frames = [[5, 3], [10], [4, 6]]
        expect(described_class.score(frames)).to eq(38)
      end
    end

    context 'candlepin bowling' do
      it 'calculates score with 3-roll frames' do
        frames = [[5, 3, 2], [10, 0, 0], [4, 6, 0]]
        expect(described_class.score(frames, type: :candlepin)).to eq(50)
      end

      it 'handles spares with 3 rolls' do
        frames = [[3, 3, 4], [5, 2, 0], [6, 1, 0]]
        result = described_class.score(frames, type: :candlepin)
        expect(result).to eq(29) # 10+5 + 7 + 7 = 29
      end

      it 'handles strikes with additional rolls' do
        frames = [[10, 0, 0], [3, 4, 1], [2, 2, 2]]
        result = described_class.score(frames, type: :candlepin)
        expect(result).to eq(31) # 10+3+4 + 8 + 6 = 31
      end

      it 'calculates theoretical perfect game' do
        frames = Array.new(9) { [10, 0, 0] } + [[10, 10, 10]]
        expect(described_class.score(frames, type: :candlepin)).to eq(220)
      end
    end

    context 'duckpin bowling' do
      it 'calculates score with 3-roll frames' do
        frames = [[3, 4, 2], [10, 0, 0], [5, 5, 0]]
        expect(described_class.score(frames, type: :duckpin)).to eq(39)
      end

      it 'handles mixed frame types' do
        frames = [[2, 3, 1], [4, 6, 0], [7, 1, 0]]
        result = described_class.score(frames, type: :duckpin)
        expect(result).to eq(31) # 6 + 10+7 + 8 = 31
      end

      it 'calculates theoretical perfect game' do
        frames = Array.new(9) { [10, 0, 0] } + [[10, 10, 10]]
        expect(described_class.score(frames, type: :duckpin)).to eq(220)
      end
    end

    context 'no-tap bowling' do
      it 'treats 9 pins as strike' do
        frames = [[5, 3], [9], [4, 6]]
        expect(described_class.score(frames, type: :no_tap)).to eq(37)
      end

      it 'still treats 10 pins as strike' do
        frames = [[5, 3], [10], [4, 6]]
        expect(described_class.score(frames, type: :no_tap)).to eq(38)
      end

      it 'calculates no-tap perfect game' do
        frames = Array.new(9) { [9] } + [[9, 9, 9]]
        expect(described_class.score(frames, type: :no_tap)).to eq(270)
      end

      it 'handles regular frames normally' do
        frames = [[5, 3], [8], [4, 5]]
        expect(described_class.score(frames, type: :no_tap)).to eq(25)
      end
    end

    it 'raises error for unsupported type' do
      frames = [[5, 3], [10], [4, 6]]
      expect do
        described_class.score(frames, type: :invalid_type)
      end.to raise_error(ArgumentError, 'Unsupported bowling type: invalid_type')
    end
  end

  describe '.candlepin_score' do
    it 'calculates candlepin score' do
      frames = [[5, 3, 2], [10, 0, 0], [4, 6, 0]]
      expect(described_class.candlepin_score(frames)).to eq(50)
    end
  end

  describe '.duckpin_score' do
    it 'calculates duckpin score' do
      frames = [[3, 4, 2], [10, 0, 0], [5, 5, 0]]
      expect(described_class.duckpin_score(frames)).to eq(39)
    end
  end

  describe '.no_tap_score' do
    it 'calculates no-tap score' do
      frames = [[5, 3], [9], [4, 6]]
      expect(described_class.no_tap_score(frames)).to eq(37)
    end
  end

  describe '.create_game' do
    it 'creates game with specified type' do
      frames = [[5, 3, 2], [10, 0, 0]]
      game = described_class.create_game(frames, type: :candlepin)

      expect(game).to be_a(BowlingGame::Game)
      expect(game.config).to be_a(BowlingGame::Config)
      expect(game.config.max_rolls_per_frame).to eq(3)
      expect(game.frames.length).to eq(2)
    end

    it 'defaults to ten-pin type' do
      frames = [[5, 3], [10]]
      game = described_class.create_game(frames)

      expect(game.config.max_rolls_per_frame).to eq(2)
      expect(game.config.strike_threshold).to eq(10)
    end
  end
end
