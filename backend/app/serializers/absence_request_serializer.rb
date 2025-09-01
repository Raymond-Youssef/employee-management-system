class AbsenceRequestSerializer < ActiveModel::Serializer
  attributes :id, :start_date, :end_date, :reason, :status, :created_at

  belongs_to :user, serializer: UserSerializer

  def reason = object.reason || 'No reason provided'
end