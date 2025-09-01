require_relative 'boot'

require 'rails'
require 'active_model/railtie'
require 'active_job/railtie'
require 'active_record/railtie'
require 'active_storage/engine'
require 'action_controller/railtie'
require 'action_mailer/railtie'
require 'action_mailbox/engine'
require 'action_text/engine'
require 'action_view/railtie'
require 'action_cable/engine'
require 'rails/test_unit/railtie'

Bundler.require(*Rails.groups)

module EmployeeProfileApi
  class Application < Rails::Application
    config.load_defaults 7.1
    config.api_only = true

    # Ensure API behavior in all environments
    config.debug_exception_response_format = :api
    
    # Allow Docker container connections
    config.hosts << "backend"
    config.hosts << "backend:3000"
    config.hosts << "localhost"
    config.hosts << "127.0.0.1"

    config.middleware.insert_before 0, Rack::Cors do
      allow do
        origins '*'
        resource '*',
                 headers: :any,
                 methods: %i[get post put patch delete options head],
                 expose: ['Authorization']
      end
    end
  end
end
