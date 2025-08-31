class Api::V1::FeedbacksController < ApplicationController
  before_action :set_employee
  
  def index
    feedbacks = @employee.received_feedbacks.recent.includes(:author)
    render json: feedbacks.map { |f| serialize_feedback(f) }
  end
  
  def create
    feedback = @employee.received_feedbacks.build(feedback_params)
    feedback.author = current_user
    
    if params[:polish_with_ai] == true
      feedback.content = polish_feedback(feedback.content)
    end
    
    if feedback.save
      render json: serialize_feedback(feedback), status: :created
    else
      render json: { errors: feedback.errors.full_messages }, status: :unprocessable_entity
    end
  end
  
  private
  
  def set_employee
    @employee = User.find(params[:employee_id])
  end
  
  def feedback_params
    params.permit(:content)
  end
  
  def serialize_feedback(feedback)
    {
      id: feedback.id,
      content: feedback.content,
      author_name: feedback.author.full_name,
      author_id: feedback.author_id,
      created_at: feedback.created_at
    }
  end
  
  def polish_feedback(content)
    begin
      HuggingFaceService.new.polish_text(content)
    rescue => e
      Rails.logger.error "Failed to polish feedback: #{e.message}"
      content
    end
  end
end