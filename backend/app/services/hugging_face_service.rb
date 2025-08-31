require 'net/http'
require 'json'

class HuggingFaceService
  API_URL = 'https://api-inference.huggingface.co/models/grammarly/coedit-large'.freeze

  def initialize
    @api_key = ENV.fetch('HUGGINGFACE_API_KEY', nil)
  end

  def polish_text(text)
    return text if @api_key.blank?

    uri = URI(API_URL)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true

    request = Net::HTTP::Post.new(uri)
    request['Authorization'] = "Bearer #{@api_key}"
    request['Content-Type'] = 'application/json'
    request.body = {
      inputs: "Fix grammar: #{text}",
      parameters: {
        max_length: 200,
        temperature: 0.7
      }
    }.to_json

    response = http.request(request)

    if response.code == '200'
      result = JSON.parse(response.body)
      result.is_a?(Array) ? result.first['generated_text'] : text
    else
      Rails.logger.error "HuggingFace API error: #{response.code} - #{response.body}"
      text
    end
  rescue StandardError => e
    Rails.logger.error "HuggingFace service error: #{e.message}"
    text
  end
end
