class UserSerializer < BaseSerializer
  attributes :id, :email, :first_name, :last_name, :full_name, :department, :position

  # Computed property to determine if user is a manager
  attribute(:is_manager) { |user| user.direct_reports.any? }
  
  # Authorization flag - tells frontend if current user can view/edit sensitive data
  attribute :show_sensitive_data do |_user, params|
    params && params[:include_sensitive] == true
  end

  # Sensitive data attributes - only shown based on permissions
  attributes :phone, :address, :salary, :hire_date, :manager_id,  if: Proc.new { |_user, params|
    params && params[:include_sensitive] == true
  }
end
