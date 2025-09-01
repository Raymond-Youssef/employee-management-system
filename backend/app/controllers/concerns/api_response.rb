module ApiResponse
  extend ActiveSupport::Concern

  private

  def render_success(data, status: :ok, **options)
    render json: data, status: status, **options
  end

  def render_unauthorized(message = 'Not authorized')
    render json: { error: message }, status: :unauthorized
  end

  def render_forbidden(message = 'Forbidden')
    render json: { error: message }, status: :forbidden
  end
end