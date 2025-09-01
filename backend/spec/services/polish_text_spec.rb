require 'rails_helper'

RSpec.describe PolishText do
  let(:text) { 'This is original text that needs polishing.' }
  let(:polish_service) { described_class.new(text) }

  describe '#initialize' do
    it 'stores the text to be polished' do
      service = described_class.new('test text')
      expect(service.instance_variable_get(:@text)).to eq('test text')
    end

    it 'accepts nil text' do
      expect { described_class.new(nil) }.not_to raise_error
    end

    it 'accepts empty string' do
      expect { described_class.new('') }.not_to raise_error
    end
  end

  describe '#call' do
    let(:hugging_face_service) { instance_double(HuggingFaceService) }

    before do
      allow(HuggingFaceService).to receive(:new).and_return(hugging_face_service)
    end

    it 'delegates to HuggingFaceService' do
      polished_text = 'This is polished text that has been improved.'
      expect(hugging_face_service).to receive(:call).with(text).and_return(polished_text)

      result = polish_service.call
      expect(result).to eq(polished_text)
    end

    it 'passes the original text to the API service' do
      expect(hugging_face_service).to receive(:call).with('This is original text that needs polishing.')
      
      polish_service.call
    end

    it 'returns the result from HuggingFaceService' do
      expected_result = 'Improved text from API'
      allow(hugging_face_service).to receive(:call).and_return(expected_result)

      result = polish_service.call
      expect(result).to eq(expected_result)
    end

    it 'handles nil text' do
      service = described_class.new(nil)
      expect(hugging_face_service).to receive(:call).with(nil)
      
      service.call
    end

    it 'handles empty string' do
      service = described_class.new('')
      expect(hugging_face_service).to receive(:call).with('')
      
      service.call
    end

    context 'when HuggingFaceService raises an error' do
      before do
        allow(hugging_face_service).to receive(:call).and_raise(StandardError.new('API error'))
      end

      it 'allows the error to bubble up' do
        expect { polish_service.call }.to raise_error(StandardError, 'API error')
      end
    end

    context 'with different text inputs' do
      it 'handles short text' do
        service = described_class.new('Hi')
        expect(hugging_face_service).to receive(:call).with('Hi')
        
        service.call
      end

      it 'handles long text' do
        long_text = 'This is a very long piece of text that contains multiple sentences and should be processed by the AI service to improve grammar, style, and overall readability of the content.'
        service = described_class.new(long_text)
        expect(hugging_face_service).to receive(:call).with(long_text)
        
        service.call
      end

      it 'handles text with special characters' do
        special_text = 'Text with @symbols, #hashtags, and émojis! 😊'
        service = described_class.new(special_text)
        expect(hugging_face_service).to receive(:call).with(special_text)
        
        service.call
      end

      it 'handles text with line breaks' do
        multiline_text = "First line\nSecond line\nThird line"
        service = described_class.new(multiline_text)
        expect(hugging_face_service).to receive(:call).with(multiline_text)
        
        service.call
      end
    end
  end

  describe '#api_service' do
    it 'returns a new instance of HuggingFaceService' do
      api_service = polish_service.send(:api_service)
      expect(api_service).to be_an_instance_of(HuggingFaceService)
    end

    it 'creates a new instance each time it is called' do
      service1 = polish_service.send(:api_service)
      service2 = polish_service.send(:api_service)
      
      expect(service1).not_to be(service2)
    end
  end

  describe 'integration with HuggingFaceService' do
    context 'when HuggingFaceService is available' do
      let(:mock_service) { instance_double(HuggingFaceService) }

      before do
        allow(HuggingFaceService).to receive(:new).and_return(mock_service)
      end

      it 'uses HuggingFaceService to process text' do
        original_text = 'Text with bad grammar and needs fix'
        improved_text = 'Text with good grammar that has been fixed'
        
        service = described_class.new(original_text)
        expect(mock_service).to receive(:call).with(original_text).and_return(improved_text)
        
        result = service.call
        expect(result).to eq(improved_text)
      end
    end

    context 'when instantiated with the same text' do
      let(:same_text) { 'Same text for multiple instances' }

      it 'each instance operates independently' do
        service1 = described_class.new(same_text)
        service2 = described_class.new(same_text)
        
        mock_service1 = instance_double(HuggingFaceService)
        mock_service2 = instance_double(HuggingFaceService)
        
        allow(HuggingFaceService).to receive(:new).and_return(mock_service1, mock_service2)
        
        expect(mock_service1).to receive(:call).with(same_text).and_return('Result 1')
        expect(mock_service2).to receive(:call).with(same_text).and_return('Result 2')
        
        result1 = service1.call
        result2 = service2.call
        
        expect(result1).to eq('Result 1')
        expect(result2).to eq('Result 2')
      end
    end
  end
end