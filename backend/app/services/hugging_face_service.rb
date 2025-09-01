require 'net/http'
require 'json'

class HuggingFaceService
  API_URL = 'https://router.huggingface.co/v1/chat/completions'.freeze

  def initialize
    @api_key = ENV.fetch('HUGGINGFACE_API_KEY', nil)
  end

  def call(text)
    return text if @api_key.blank?

    request = init_request(text)

    response = http.request(request)

    if response.code == '200'
      parse_response(response)
    else
      Rails.logger.error "HuggingFace API error: #{response.code} - #{response.body}"
      text
    end
  rescue StandardError => e
    Rails.logger.error "HuggingFace service error: #{e.message}"
    text
  end

  private

  def uri = @uri ||= URI(API_URL)

  def http
    @http ||=
      begin
        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = true
        http
      end
  end

  def init_request(text)
    request = Net::HTTP::Post.new(uri)
    request['Authorization'] = "Bearer #{@api_key}"
    request['Content-Type'] = 'application/json'
    request.body = {
      **model_prompt,
      messages: [{
        role: 'user',
        content: "Polish this text: '#{text}'"
      }]
    }.to_json

    request
  end

  def parse_response(response)
    result = JSON.parse(response.body)
    JSON.parse(result['choices'][0]['message']['content'])['result']
  end

  def model_prompt
    {
      model: 'openai/gpt-oss-120b',
      max_tokens: 3500,
      temperature: 0.7,
      top_p: 0.5,
      stream: false,
      response_format:
    }
  end

  def response_format
    {
      type: 'json_schema',
      json_schema: {
        schema: {
          type: 'object',
          properties: {
            result: {
              type: 'string'
            }
          },
          required: [],
          additionalProperties: false
        },
        strict: true
      }
    }
  end
end
