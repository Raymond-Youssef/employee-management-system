class AbsenceRequestSerializer
  include JSONAPI::Serializer
  
  attributes :id, :start_date, :end_date, :status, :created_at

  attribute(:reason) { |object| object.reason || 'No reason provided' }

  belongs_to :user, serializer: UserSerializer
end