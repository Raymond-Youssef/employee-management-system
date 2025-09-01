module ExceptionHandler
  extend ActiveSupport::Concern

  included do
    rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
    rescue_from ActiveRecord::RecordInvalid, with: :record_invalid
    rescue_from JWT::DecodeError, with: :unauthorized_request
    rescue_from StandardError, with: :internal_server_error
  end

  private

  def record_not_found(exception)
    render json: { error: exception.message }, status: :not_found
  end

  def record_invalid(exception)
    render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
  end

  def unauthorized_request(exception)
    render_unauthorized(exception.message)
  end

  def internal_server_error(exception)
    Rails.logger.error exception.message
    Rails.logger.error exception.backtrace.join("\n")
    
    render json: { error: 'Internal server error' }, status: :internal_server_error
  end
end