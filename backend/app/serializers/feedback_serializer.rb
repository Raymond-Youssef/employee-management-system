class FeedbackSerializer
  include JSONAPI::Serializer
  
  attributes :id, :content, :created_at

  belongs_to :author, serializer: UserSerializer
  belongs_to :employee, serializer: UserSerializer
end