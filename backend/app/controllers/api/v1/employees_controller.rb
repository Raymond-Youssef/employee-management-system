module Api
  module V1
    class EmployeesController < ApplicationController
      before_action :set_employee, only: %i[show update]

      # TODO: paginate
      def index
        employees = User.all
        serialized_employees = employees.map { |employee| serialize_employee(employee, include_sensitive: false) }
        render_success(serialized_employees)
      end

      def show
        can_view_sensitive = current_user.can_view_sensitive_data?(@employee)
        render_success(serialize_employee(@employee, include_sensitive: can_view_sensitive))
      end

      def current
        render_success(serialize_employee(current_user, include_sensitive: true))
      end

      def update
        authorize(:self_or_manager, user: @employee)

        @employee.update!(employee_params)
        render_success(serialize_employee(@employee, include_sensitive: true))
      end

      private

      def set_employee
        @employee = User.find(params[:id])
      end

      def employee_params
        params.permit(:email, :first_name, :last_name, :department, :position, :phone, :hire_date, :manager_id, :salary,
                      :address)
      end

      def serialize_employee(employee, include_sensitive: false)
        serialized = UserSerializer.new(employee, params: { include_sensitive: include_sensitive })
        serialized.serializable_hash[:data][:attributes]
      end
    end
  end
end
