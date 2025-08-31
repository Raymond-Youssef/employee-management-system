class Feedback < ApplicationRecord
  belongs_to :author, class_name: 'User'
  belongs_to :employee, class_name: 'User'

  validates :content, presence: true

  scope :recent, -> { order(created_at: :desc) }
end
