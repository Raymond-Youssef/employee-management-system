class User < ApplicationRecord
  has_secure_password
  
  has_many :given_feedbacks, class_name: 'Feedback', foreign_key: 'author_id'
  has_many :received_feedbacks, class_name: 'Feedback', foreign_key: 'employee_id'
  has_many :absence_requests
  has_many :managed_users, class_name: 'User', foreign_key: 'manager_id'
  belongs_to :manager, class_name: 'User', optional: true
  
  validates :email, presence: true, uniqueness: true
  validates :first_name, :last_name, :role, presence: true
  
  enum role: %w[employee manager].index_by(&:to_sym)
  
  def full_name
    "#{first_name} #{last_name}"
  end
  
  def is_manager_of?(user)
    user.manager_id == self.id
  end
  
  def can_view_sensitive_data?(user)
    self == user || is_manager_of?(user)
  end
end