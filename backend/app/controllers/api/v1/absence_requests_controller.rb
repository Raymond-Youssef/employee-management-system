module Api
  module V1
    class AbsenceRequestsController < ApplicationController
      before_action :set_employee
      before_action :set_absence_request, only: [:update]

      def index
        if current_user == @employee || current_user.is_manager_of?(@employee)
          absence_requests = @employee.absence_requests.upcoming
          render json: absence_requests.map { |ar| serialize_absence_request(ar) }
        else
          render json: { error: 'Not authorized' }, status: :forbidden
        end
      end

      def create
        if current_user == @employee
          absence_request = @employee.absence_requests.build(absence_request_params)

          if absence_request.save
            render json: serialize_absence_request(absence_request), status: :created
          else
            render json: { errors: absence_request.errors.full_messages }, status: :unprocessable_entity
          end
        else
          render json: { error: 'Not authorized' }, status: :forbidden
        end
      end

      def update
        if current_user.is_manager_of?(@employee)
          if @absence_request.update(status: params[:status])
            render json: serialize_absence_request(@absence_request)
          else
            render json: { errors: @absence_request.errors.full_messages }, status: :unprocessable_entity
          end
        else
          render json: { error: 'Not authorized' }, status: :forbidden
        end
      end

      private

      def set_employee
        @employee = User.find(params[:employee_id])
      end

      def set_absence_request
        @absence_request = @employee.absence_requests.find(params[:id])
      end

      def absence_request_params
        params.permit(:start_date, :end_date, :reason)
      end

      def serialize_absence_request(absence_request)
        {
          id: absence_request.id,
          start_date: absence_request.start_date,
          end_date: absence_request.end_date,
          reason: absence_request.reason || 'No reason provided',
          status: absence_request.status,
          created_at: absence_request.created_at
        }
      end
    end
  end
end
