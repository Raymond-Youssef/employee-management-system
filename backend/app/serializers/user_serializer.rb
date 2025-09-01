class UserSerializer < ActiveModel::Serializer
  attributes :id, :email, :first_name, :last_name, :full_name, :department, :position

  # Sensitive data attributes - only shown based on permissions
  attributes :phone, :address, :salary, :hire_date, :manager_id, if: :include_sensitive_data?

  private

  def include_sensitive_data? = instance_options[:include_sensitive] == true
end