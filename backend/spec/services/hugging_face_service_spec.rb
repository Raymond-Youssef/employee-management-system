require 'rails_helper'

RSpec.describe HuggingFaceService do
  let(:service) { described_class.new }
  let(:text) { 'This text needs grammar fixing and improvement.' }

  describe '#initialize' do
    context 'when HUGGINGFACE_API_KEY is set' do
      before do
        allow(ENV).to receive(:fetch).with('HUGGINGFACE_API_KEY', nil).and_return('test_api_key')
      end

      it 'stores the API key' do
        service = described_class.new
        expect(service.instance_variable_get(:@api_key)).to eq('test_api_key')
      end
    end

    context 'when HUGGINGFACE_API_KEY is not set' do
      before do
        allow(ENV).to receive(:fetch).with('HUGGINGFACE_API_KEY', nil).and_return(nil)
      end

      it 'stores nil as the API key' do
        service = described_class.new
        expect(service.instance_variable_get(:@api_key)).to be_nil
      end
    end

    context 'when HUGGINGFACE_API_KEY is empty string' do
      before do
        allow(ENV).to receive(:fetch).with('HUGGINGFACE_API_KEY', nil).and_return('')
      end

      it 'stores empty string as the API key' do
        service = described_class.new
        expect(service.instance_variable_get(:@api_key)).to eq('')
      end
    end
  end

  describe '#call' do
    context 'when API key is blank' do
      before do
        allow(ENV).to receive(:fetch).with('HUGGINGFACE_API_KEY', nil).and_return(nil)
      end

      it 'returns the original text without making API call' do
        service = described_class.new
        result = service.call(text)
        expect(result).to eq(text)
      end

      it 'does not make HTTP requests' do
        expect(Net::HTTP).not_to receive(:new)
        service = described_class.new
        service.call(text)
      end
    end

    context 'when API key is empty string' do
      before do
        allow(ENV).to receive(:fetch).with('HUGGINGFACE_API_KEY', nil).and_return('')
      end

      it 'returns the original text' do
        service = described_class.new
        result = service.call(text)
        expect(result).to eq(text)
      end
    end

    context 'when API key is present' do
      let(:api_key) { 'hf_test_api_key_12345' }

      before do
        allow(ENV).to receive(:fetch).with('HUGGINGFACE_API_KEY', nil).and_return(api_key)
      end

      context 'when API call would succeed' do
        let(:mock_http) { instance_double(Net::HTTP) }
        let(:mock_response) { instance_double(Net::HTTPResponse) }
        let(:successful_api_response) do
          {
            'choices' => [{
              'message' => {
                'content' => '{"result": "This text needs grammar fixing and improvement, and it has been polished."}'
              }
            }]
          }.to_json
        end

        before do
          allow(Net::HTTP).to receive(:new).and_return(mock_http)
          allow(mock_http).to receive(:use_ssl=)
          allow(mock_http).to receive(:request).and_return(mock_response)
          allow(mock_response).to receive_messages(code: '200', body: successful_api_response)
        end

        it 'returns the polished text from API response' do
          result = service.call(text)
          expect(result).to eq('This text needs grammar fixing and improvement, and it has been polished.')
        end

        it 'makes HTTPS connection' do
          service.call(text)
          expect(mock_http).to have_received(:use_ssl=).with(true)
        end

        context 'when API returns response without choices' do
          before do
            allow(mock_response).to receive(:body).and_return({ 'error' => 'No choices' }.to_json)
          end

          it 'returns original text for unexpected response format' do
            result = service.call(text)
            expect(result).to eq(text)
          end
        end

        context 'when API returns empty choices array' do
          before do
            allow(mock_response).to receive(:body).and_return({ 'choices' => [] }.to_json)
          end

          it 'returns original text' do
            result = service.call(text)
            expect(result).to eq(text)
          end
        end

        context 'when API returns choices without message content' do
          before do
            allow(mock_response).to receive(:body).and_return({
              'choices' => [{ 'other_field' => 'value' }]
            }.to_json)
          end

          it 'returns original text' do
            result = service.call(text)
            expect(result).to eq(text)
          end
        end

        context 'when message content is not valid JSON' do
          before do
            allow(mock_response).to receive(:body).and_return({
              'choices' => [{
                'message' => {
                  'content' => 'invalid json string'
                }
              }]
            }.to_json)
          end

          it 'returns original text' do
            result = service.call(text)
            expect(result).to eq(text)
          end
        end
      end

      context 'when API responds with error status' do
        let(:mock_http) { instance_double(Net::HTTP) }
        let(:mock_response) { instance_double(Net::HTTPResponse) }

        before do
          allow(Net::HTTP).to receive(:new).and_return(mock_http)
          allow(mock_http).to receive(:use_ssl=)
          allow(mock_http).to receive(:request).and_return(mock_response)
          allow(mock_response).to receive_messages(code: '429', body: 'Rate limit exceeded')
          allow(Rails.logger).to receive(:error)
        end

        it 'returns the original text' do
          result = service.call(text)
          expect(result).to eq(text)
        end

        it 'logs the error' do
          service.call(text)
          expect(Rails.logger).to have_received(:error).with('HuggingFace API error: 429 - Rate limit exceeded')
        end
      end

      context 'when HTTP request fails' do
        let(:mock_http) { instance_double(Net::HTTP) }

        before do
          allow(Net::HTTP).to receive(:new).and_return(mock_http)
          allow(mock_http).to receive(:use_ssl=)
          allow(mock_http).to receive(:request).and_raise(StandardError.new('Connection failed'))
          allow(Rails.logger).to receive(:error)
        end

        it 'returns the original text' do
          result = service.call(text)
          expect(result).to eq(text)
        end

        it 'logs the error' do
          service.call(text)
          expect(Rails.logger).to have_received(:error).with('HuggingFace service error: Connection failed')
        end
      end
    end

    context 'with different text inputs when no API key' do
      before do
        allow(ENV).to receive(:fetch).with('HUGGINGFACE_API_KEY', nil).and_return(nil)
      end

      it 'handles nil text by returning nil' do
        result = service.call(nil)
        expect(result).to be_nil
      end

      it 'handles empty string' do
        result = service.call('')
        expect(result).to eq('')
      end
    end
  end

  describe 'URI configuration' do
    it 'uses the correct API endpoint' do
      expect(described_class::API_URL).to eq('https://router.huggingface.co/v1/chat/completions')
    end
  end
end
