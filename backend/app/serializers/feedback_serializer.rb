class FeedbackSerializer < BaseSerializer
  attributes :id, :content, :created_at, :updated_at

  belongs_to :author, serializer: UserSerializer
  belongs_to :employee, serializer: UserSerializer
end
