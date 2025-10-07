# frozen_string_literal: true

require 'spec_helper'
require 'rack/test'
require_relative '../app'

RSpec.describe BowlingWebApp do
  include Rack::Test::Methods

  def app
    BowlingWebApp
  end

  describe 'GET /' do
    it 'returns the main HTML page' do
      get '/'
      expect(last_response).to have_http_status(:ok)
      expect(last_response.headers['Content-Type']).to include('text/html')
      expect(last_response.body).to include('Professional Bowling Scorer')
    end
  end

  describe 'GET /api/score' do
    context 'with valid ten-pin data' do
      it 'calculates score correctly' do
        get '/api/score', frames: '[[5,3],[10],[4,6]]', type: 'ten_pin'

        expect(last_response).to have_http_status(:ok)
        expect(last_response.headers['Content-Type']).to include('application/json')

        response = JSON.parse(last_response.body)
        expect(response['score']).to eq(38)
        expect(response['bowling_type']).to eq('ten_pin')
        expect(response['frames_count']).to eq(3)
        expect(response['breakdown']).to be_an(Array)
      end
    end

    context 'with valid candlepin data' do
      it 'calculates score correctly' do
        get '/api/score', frames: '[[5,3,2],[10,0,0]]', type: 'candlepin'

        expect(last_response).to have_http_status(:ok)
        response = JSON.parse(last_response.body)
        expect(response['score']).to eq(30)
        expect(response['bowling_type']).to eq('candlepin')
      end
    end

    context 'with invalid data' do
      it 'returns error for empty frames' do
        get '/api/score', frames: '[]', type: 'ten_pin'

        expect(last_response).to have_http_status(:ok)
        response = JSON.parse(last_response.body)
        expect(response['error']).to include('No frames provided')
      end

      it 'returns error for invalid JSON' do
        get '/api/score', frames: 'invalid', type: 'ten_pin'

        expect(last_response).to have_http_status(:ok)
        response = JSON.parse(last_response.body)
        expect(response['error']).to eq('Invalid frame data format')
      end
    end

    context 'with missing parameters' do
      it 'uses default ten-pin type' do
        get '/api/score', frames: '[[5,3],[10],[4,6]]'

        expect(last_response).to have_http_status(:ok)
        response = JSON.parse(last_response.body)
        expect(response['bowling_type']).to eq('ten_pin')
      end
    end
  end

  describe 'GET /api/docs' do
    it 'returns API documentation' do
      get '/api/docs'

      expect(last_response).to have_http_status(:ok)
      expect(last_response.headers['Content-Type']).to include('application/json')

      response = JSON.parse(last_response.body)
      expect(response['title']).to eq('Bowling Game Scorer API')
      expect(response['version']).to eq(BowlingGame::VERSION)
      expect(response['endpoints']).to be_a(Hash)
    end
  end

  describe 'error handling' do
    it 'handles malformed requests gracefully' do
      get '/api/score', frames: 'malformed'

      expect(last_response).to have_http_status(:ok)
      response = JSON.parse(last_response.body)
      expect(response['error']).to eq('Invalid frame data format')
    end

    it 'handles missing frames parameter' do
      get '/api/score', type: 'ten_pin'

      expect(last_response).to have_http_status(:ok)
      response = JSON.parse(last_response.body)
      expect(response['error']).to include('Calculation error')
    end

    it 'handles calculation errors' do
      # Force a StandardError by creating frames that will cause issues
      allow(BowlingGame::Convenience).to receive(:score).and_raise(StandardError, 'Test error')

      get '/api/score', frames: '[[5,3]]', type: 'ten_pin'

      expect(last_response).to have_http_status(:ok)
      response = JSON.parse(last_response.body)
      expect(response['error']).to eq('Calculation error: Test error')
    end

    it 'handles ArgumentError from invalid frames' do
      get '/api/score', frames: '[[15,3]]', type: 'ten_pin'

      expect(last_response).to have_http_status(:ok)
      response = JSON.parse(last_response.body)
      expect(response['error']).to include('Invalid pin count')
    end
  end
end
