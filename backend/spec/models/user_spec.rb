require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_uniqueness_of(:email) }
    it { is_expected.to validate_presence_of(:first_name) }
    it { is_expected.to validate_presence_of(:last_name) }
  end

  describe 'associations' do
    it { is_expected.to have_many(:given_feedbacks).class_name('Feedback').with_foreign_key('author_id') }
    it { is_expected.to have_many(:received_feedbacks).class_name('Feedback').with_foreign_key('employee_id') }
    it { is_expected.to have_many(:absence_requests) }
    it { is_expected.to have_many(:direct_reports).class_name('User').with_foreign_key('manager_id') }
    it { is_expected.to belong_to(:manager).class_name('User').optional }
  end

  describe 'instance methods' do
    let!(:manager) { Fabricate(:user) }
    let!(:employee) { Fabricate(:user, manager:) }
    let!(:sub_manager) { Fabricate(:user, manager:) }
    let!(:sub_employee) { Fabricate(:user, manager:) }

    describe '#full_name' do
      it 'returns first name and last name concatenated' do
        user = described_class.new(first_name: 'John', last_name: 'Doe')
        expect(user.full_name).to eq 'John Doe'
      end
    end

    describe '#all_subordinates' do
      it 'returns all subordinates recursively' do
        manager.reload
        result = manager.all_subordinates
        expect(result).to contain_exactly(employee, sub_manager, sub_employee)
      end

      it 'returns empty array for users with no direct reports' do
        expect(employee.all_subordinates).to eq []
      end
    end

    describe '#management_chain' do
      it 'returns chain of managers up to the top' do
        expect(sub_employee.management_chain).to eq [sub_manager, manager]
      end

      it 'returns empty array for top-level managers' do
        expect(manager.management_chain).to eq []
      end
    end

    describe '#is_in_management_chain_of?' do
      it 'returns true if user is in the management chain' do
        expect(manager.is_in_management_chain_of?(sub_employee)).to be true
        expect(sub_manager.is_in_management_chain_of?(sub_employee)).to be true
      end

      it 'returns false if user is not in the management chain' do
        expect(employee.is_in_management_chain_of?(sub_employee)).to be false
      end
    end

    describe '#is_direct_manager_of?' do
      it 'returns true if user is direct manager' do
        expect(manager.is_direct_manager_of?(employee)).to be true
      end

      it 'returns false if user is not direct manager' do
        expect(manager.is_direct_manager_of?(sub_employee)).to be false
      end
    end

    describe '#can_manage?' do
      it 'returns true if user can manage another user' do
        expect(manager.can_manage?(employee)).to be true
        expect(manager.can_manage?(sub_employee)).to be true
      end

      it 'returns false if user cannot manage another user' do
        expect(employee.can_manage?(manager)).to be false
      end
    end

    describe '#can_view_sensitive_data?' do
      it 'returns true if viewing own data' do
        expect(employee.can_view_sensitive_data?(employee)).to be true
      end

      it 'returns true if user can manage the other user' do
        expect(manager.can_view_sensitive_data?(employee)).to be true
      end

      it 'returns false if user cannot manage the other user' do
        expect(employee.can_view_sensitive_data?(manager)).to be false
      end
    end
  end
end
