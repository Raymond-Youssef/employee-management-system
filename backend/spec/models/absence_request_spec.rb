require 'rails_helper'

RSpec.describe AbsenceRequest, type: :model do
  let(:user) { Fabricate(:user) }

  describe 'validations' do
    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:end_date) }

    it 'validates end_date is after start_date' do
      absence_request = described_class.new(
        user:,
        start_date: Time.zone.today,
        end_date: Date.yesterday
      )
      expect(absence_request).not_to be_valid
      expect(absence_request.errors[:end_date]).to include('must be after the start date')
    end

    it 'is valid when end_date is after start_date' do
      absence_request = described_class.new(
        user:,
        start_date: Time.zone.today,
        end_date: Date.tomorrow,
        reason: 'Vacation'
      )
      expect(absence_request).to be_valid
    end

    it 'is valid when end_date equals start_date' do
      absence_request = described_class.new(
        user:,
        start_date: Time.zone.today,
        end_date: Time.zone.today,
        reason: 'Sick day'
      )
      expect(absence_request).to be_valid
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  describe 'enums' do
    it 'defines status enum with string values' do
      expect(described_class.statuses).to eq({
                                               'pending' => 'pending',
                                               'approved' => 'approved',
                                               'rejected' => 'rejected'
                                             })
    end
  end

  describe 'scopes' do
    let!(:past_request) do
      Fabricate(:absence_request, user: user, start_date: 1.week.ago, end_date: 6.days.ago, reason: 'Past vacation')
    end
    let!(:current_request) do
      Fabricate(:absence_request, user: user, start_date: Time.zone.today, end_date: Date.tomorrow,
                                  reason: 'Current time off')
    end
    let!(:future_request) do
      Fabricate(:absence_request, user: user, start_date: 1.week.from_now, end_date: 10.days.from_now,
                                  reason: 'Future vacation')
    end

    describe '.upcoming' do
      it 'returns only upcoming requests ordered by start_date' do
        upcoming = described_class.upcoming.where(user: user).to_a
        expect(upcoming).to eq [current_request, future_request]
      end
    end
  end
end
