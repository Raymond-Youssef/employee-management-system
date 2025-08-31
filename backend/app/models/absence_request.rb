class AbsenceRequest < ApplicationRecord
  belongs_to :user
  
  validates :start_date, :end_date, presence: true
  validate :end_date_after_start_date
  
  enum status: %w[pending approved rejected].index_by(&:to_sym)
  
  scope :upcoming, -> { where('start_date >= ?', Date.today).order(:start_date) }
  
  private
  
  def end_date_after_start_date
    return if end_date.blank? || start_date.blank?
    
    if end_date < start_date
      errors.add(:end_date, "must be after the start date")
    end
  end
end