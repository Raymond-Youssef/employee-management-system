module Api
  module V1
    class EmployeesController < ApplicationController
      before_action :set_employee, only: %i[show update]

      # TODO: paginate
      def index
        employees = User.all
        render_success employees, each_serializer: UserSerializer, include_sensitive: false
      end

      def show
        can_view_sensitive = current_user.can_view_sensitive_data?(@employee)
        render_success @employee, serializer: UserSerializer, include_sensitive: can_view_sensitive
      end

      def current
        render_success current_user, serializer: UserSerializer, include_sensitive: true
      end

      def update
        authorize(:sensitive_data)
        
        @employee.update!(employee_params)
        render_success @employee, serializer: UserSerializer, include_sensitive: true
      end

      private

      def set_employee
        @employee = User.find(params[:id])
      end

      def employee_params
        params.permit(:email, :first_name, :last_name, :department, :position, :phone, :hire_date, :manager_id, :salary,
                      :address)
      end


    end
  end
end
