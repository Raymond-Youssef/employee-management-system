require 'net/http'
require 'json'

class PolishText
  def initialize(text)
    @text = text
  end

  def call
    api_service.call(@text)
  end

  private

  def api_service
    HuggingFaceService.new
  end
end
