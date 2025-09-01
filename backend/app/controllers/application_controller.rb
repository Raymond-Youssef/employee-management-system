class ApplicationController < ActionController::API
  include ExceptionHandler
  include ApiResponse
  include Auth
end
