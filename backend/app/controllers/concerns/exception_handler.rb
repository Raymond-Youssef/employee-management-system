module ExceptionHandler
  extend ActiveSupport::Concern

  included do
    rescue_from Auth::ForbiddenError, with: :render_forbidden
    rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
    rescue_from ActiveRecord::RecordInvalid, with: :record_invalid
    rescue_from JWT::DecodeError, with: :unauthorized_request
  end

  private

  def record_not_found(exception)
    render json: { error: exception.message }, status: :not_found
  end

  def record_invalid(exception)
    render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_content
  end

  def unauthorized_request(exception)
    render_unauthorized(exception.message)
  end
end
