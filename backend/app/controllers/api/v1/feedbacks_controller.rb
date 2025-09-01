module Api
  module V1
    class FeedbacksController < ApplicationController
      before_action :set_employee

      def index
        feedbacks = @employee.received_feedbacks.recent.includes(:author, :employee)
        render_success FeedbackSerializer.attributes_only(feedbacks)
      end

      def create
        feedback = @employee.received_feedbacks.build(feedback_params)
        feedback.author = current_user

        if params[:polish_with_ai].to_s.eql?('true')
          feedback.content = PolishText.new(feedback.content).call
        end

        feedback.save!
        render_success FeedbackSerializer.attributes_only(feedback), status: :created
      end

      private

      def set_employee
        @employee = User.find(params[:employee_id])
      end

      def feedback_params
        params.permit(:content)
      end
    end
  end
end
