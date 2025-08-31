require 'rails_helper'

RSpec.describe Feedback, type: :model do
  let(:author) { Fabricate(:user) }
  let(:employee) { Fabricate(:user) }

  describe 'validations' do
    it { is_expected.to validate_presence_of(:content) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:author).class_name('User') }
    it { is_expected.to belong_to(:employee).class_name('User') }
  end

  describe 'scopes' do
    let!(:old_feedback) { Fabricate(:feedback, author:, employee:, created_at: 2.days.ago) }
    let!(:new_feedback) { Fabricate(:feedback, author:, employee:, created_at: 1.day.ago) }

    describe '.recent' do
      it 'orders feedback by created_at descending' do
        expect(described_class.recent.where(author: author).to_a).to eq [new_feedback, old_feedback]
      end
    end
  end

  describe 'creation' do
    it 'can be created with valid attributes' do
      feedback = Fabricate(:feedback,
                           content: 'Excellent performance this quarter!',
                           author: author,
                           employee: employee)

      expect(feedback.content).to eq 'Excellent performance this quarter!'
      expect(feedback.author).to eq author
      expect(feedback.employee).to eq employee
      expect(feedback.created_at).to be_present
    end
  end
end
