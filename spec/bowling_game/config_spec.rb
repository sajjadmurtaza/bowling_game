# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BowlingGame::Config do
  describe '.new' do
    it 'creates config with default ten-pin values' do
      config = described_class.new
      expect(config.max_frames).to eq(10)
      expect(config.max_pins).to eq(10)
      expect(config.max_rolls_per_frame).to eq(2)
      expect(config.strike_threshold).to eq(10)
    end

    it 'accepts custom values' do
      config = described_class.new(
        max_frames: 8,
        max_pins: 12,
        max_rolls_per_frame: 3,
        strike_threshold: 9
      )
      expect(config.max_frames).to eq(8)
      expect(config.max_pins).to eq(12)
      expect(config.max_rolls_per_frame).to eq(3)
      expect(config.strike_threshold).to eq(9)
    end
  end

  describe '.ten_pin' do
    subject { described_class.ten_pin }

    it 'creates standard ten-pin configuration' do
      expect(subject.max_frames).to eq(10)
      expect(subject.max_pins).to eq(10)
      expect(subject.max_rolls_per_frame).to eq(2)
      expect(subject.strike_threshold).to eq(10)
    end
  end

  describe '.candlepin' do
    subject { described_class.candlepin }

    it 'creates candlepin configuration' do
      expect(subject.max_frames).to eq(10)
      expect(subject.max_pins).to eq(10)
      expect(subject.max_rolls_per_frame).to eq(3)
      expect(subject.strike_threshold).to eq(10)
    end
  end

  describe '.duckpin' do
    subject { described_class.duckpin }

    it 'creates duckpin configuration' do
      expect(subject.max_frames).to eq(10)
      expect(subject.max_pins).to eq(10)
      expect(subject.max_rolls_per_frame).to eq(3)
      expect(subject.strike_threshold).to eq(10)
    end
  end

  describe '.no_tap' do
    subject { described_class.no_tap }

    it 'creates no-tap configuration' do
      expect(subject.max_frames).to eq(10)
      expect(subject.max_pins).to eq(10)
      expect(subject.max_rolls_per_frame).to eq(2)
      expect(subject.strike_threshold).to eq(9)
    end
  end

  describe '#strike?' do
    context 'with ten-pin config' do
      subject { described_class.ten_pin }

      it 'returns true for 10 pins' do
        expect(subject.strike?([10])).to be true
      end

      it 'returns false for 9 pins' do
        expect(subject.strike?([9])).to be false
      end

      it 'returns false for empty rolls' do
        expect(subject.strike?([])).to be false
      end
    end

    context 'with no-tap config' do
      subject { described_class.no_tap }

      it 'returns true for 9 pins' do
        expect(subject.strike?([9])).to be true
      end

      it 'returns true for 10 pins' do
        expect(subject.strike?([10])).to be true
      end

      it 'returns false for 8 pins' do
        expect(subject.strike?([8])).to be false
      end
    end
  end

  describe '#spare?' do
    context 'with ten-pin config' do
      subject { described_class.ten_pin }

      it 'returns true for 2 rolls summing to 10' do
        expect(subject.spare?([5, 5])).to be true
        expect(subject.spare?([4, 6])).to be true
        expect(subject.spare?([1, 9])).to be true
      end

      it 'returns false for strike' do
        expect(subject.spare?([10])).to be false
      end

      it 'returns false for less than 10' do
        expect(subject.spare?([4, 5])).to be false
      end

      it 'returns false for more than 2 rolls' do
        expect(subject.spare?([3, 3, 4])).to be false
      end

      it 'returns false for empty rolls' do
        expect(subject.spare?([])).to be false
      end
    end

    context 'with candlepin config' do
      subject { described_class.candlepin }

      it 'returns true for 3 rolls summing to 10' do
        expect(subject.spare?([3, 3, 4])).to be true
        expect(subject.spare?([2, 5, 3])).to be true
      end

      it 'returns true for 2 rolls summing to 10' do
        expect(subject.spare?([5, 5])).to be true
      end

      it 'returns false for strike' do
        expect(subject.spare?([10, 0, 0])).to be false
      end

      it 'returns false for less than 10' do
        expect(subject.spare?([3, 3, 3])).to be false
      end

      it 'returns false for more than 3 rolls' do
        expect(subject.spare?([2, 2, 3, 3])).to be false
      end
    end
  end
end
