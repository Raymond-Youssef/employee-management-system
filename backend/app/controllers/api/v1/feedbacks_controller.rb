module Api
  module V1
    class FeedbacksController < ApplicationController
      before_action :set_employee

      def index
        feedbacks = @employee.received_feedbacks.recent.includes(:author)
        render_success feedbacks, each_serializer: FeedbackSerializer
      end

      def create
        feedback = @employee.received_feedbacks.build(feedback_params)
        feedback.author = current_user

        feedback.content = polish_feedback(feedback.content) if params[:polish_with_ai] == true

        feedback.save!
        render_success feedback, serializer: FeedbackSerializer, status: :created
      end

      private

      def set_employee
        @employee = User.find(params[:employee_id])
      end

      def feedback_params
        params.permit(:content)
      end


      def polish_feedback(content)
        PolishText.new(content).call
      rescue StandardError => e
        Rails.logger.error "Failed to polish feedback: #{e.message}"
        content
      end
    end
  end
end
