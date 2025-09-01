module ApiHelpers
  def json_response
    JSON.parse(response.body)
  end
  
  def auth_headers(user = nil)
    return {} unless user
    
    token = JsonWebToken.encode(user_id: user.id)
    { 'Authorization' => "Bearer #{token}" }
  end
  
  def api_headers
    { 'HOST' => 'localhost' }
  end
end

RSpec.configure do |config|
  config.include ApiHelpers, type: :request
end