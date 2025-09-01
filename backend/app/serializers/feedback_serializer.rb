class FeedbackSerializer < BaseSerializer
  attributes :id, :content, :created_at, :updated_at

  attribute :author do |feedback|
    UserSerializer.attributes_only(feedback.author)
  end

  attribute :employee do |feedback|
    UserSerializer.attributes_only(feedback.employee)
  end
end
