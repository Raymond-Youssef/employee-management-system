module Auth
  extend ActiveSupport::Concern

  included { before_action :authenticate_request }

  private

  def authenticate_request
    header = request.headers['Authorization']
    header = header.split.last if header

    return render_unauthorized('Missing token') unless header

    decoded = JsonWebToken.decode(header)
    @current_user = User.find(decoded[:user_id])
  rescue JWT::DecodeError => e
    render_unauthorized(e.message)
  end

  def authorize(*permissions, user: nil)
    target_user = user || @employee || @user
    
    permissions.each do |permission|
      case permission
      when :self
        return render_forbidden unless current_user == target_user
      when :manager
        return render_forbidden unless current_user.can_manage?(target_user)
      when :self_or_manager
        return render_forbidden unless current_user == target_user || current_user.can_manage?(target_user)
      when :sensitive_data
        return render_forbidden unless current_user.can_view_sensitive_data?(target_user)
      else
        raise ArgumentError, "Unknown permission: #{permission}"
      end
    end
  end

  attr_reader :current_user
end