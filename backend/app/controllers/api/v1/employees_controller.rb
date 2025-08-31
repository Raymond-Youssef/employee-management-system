module Api
  module V1
    class EmployeesController < ApplicationController
      before_action :set_employee, only: %i[show update destroy]

      def index
        employees = User.all
        render json: employees.map { |e| serialize_employee(e, false) }
      end

      def show
        can_view_sensitive = current_user.can_view_sensitive_data?(@employee)
        render json: serialize_employee(@employee, can_view_sensitive)
      end

      def current
        render json: serialize_employee(current_user, true)
      end

      def update
        if current_user.can_view_sensitive_data?(@employee)
          if @employee.update(employee_params)
            render json: serialize_employee(@employee, true)
          else
            render json: { errors: @employee.errors.full_messages }, status: :unprocessable_entity
          end
        else
          render json: { error: 'Not authorized' }, status: :forbidden
        end
      end

      private

      def set_employee
        @employee = User.find(params[:id])
      end

      def employee_params
        params.permit(:email, :first_name, :last_name, :department, :position, :phone, :hire_date, :manager_id, :salary,
                      :address)
      end

      def serialize_employee(employee, include_sensitive)
        data = {
          id: employee.id,
          email: employee.email,
          first_name: employee.first_name,
          last_name: employee.last_name,
          full_name: employee.full_name,
          department: employee.department,
          position: employee.position,
          hire_date: employee.hire_date,
          role: employee.role
        }

        if include_sensitive
          data.merge!({
                        phone: employee.phone,
                        address: employee.address,
                        salary: employee.salary,
                        manager_id: employee.manager_id
                      })
        end

        data
      end
    end
  end
end
