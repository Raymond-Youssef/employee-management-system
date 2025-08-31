class User < ApplicationRecord
  has_secure_password

  has_many :given_feedbacks, class_name: 'Feedback', foreign_key: 'author_id'
  has_many :received_feedbacks, class_name: 'Feedback', foreign_key: 'employee_id'
  has_many :absence_requests
  has_many :direct_reports, class_name: 'User', foreign_key: 'manager_id'
  belongs_to :manager, class_name: 'User', optional: true

  validates :email, presence: true, uniqueness: true
  validates :first_name, :last_name, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end

  def all_subordinates
    direct_reports + direct_reports.flat_map(&:all_subordinates)
  end

  def management_chain
    chain = []
    current = manager
    while current
      chain << current
      current = current.manager
    end
    chain
  end

  def is_in_management_chain_of?(user)
    user.management_chain.include?(self)
  end

  def is_direct_manager_of?(user)
    user.manager_id == id
  end

  def can_manage?(user)
    is_in_management_chain_of?(user)
  end

  def can_view_sensitive_data?(user)
    self == user || can_manage?(user)
  end
end
