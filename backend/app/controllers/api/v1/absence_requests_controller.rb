module Api
  module V1
    class AbsenceRequestsController < ApplicationController
      before_action :set_employee
      before_action :set_absence_request, only: [:update]

      def index
        authorize(:self_or_manager)
        
        absence_requests = @employee.absence_requests.upcoming
        render_success absence_requests, each_serializer: AbsenceRequestSerializer
      end

      def create
        authorize(:self)
        
        absence_request = @employee.absence_requests.build(absence_request_params)
        absence_request.save!
        render_success absence_request, serializer: AbsenceRequestSerializer, status: :created
      end

      def update
        authorize(:manager)
        
        @absence_request.update!(status: params[:status])
        render_success @absence_request, serializer: AbsenceRequestSerializer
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
    end
  end
end
