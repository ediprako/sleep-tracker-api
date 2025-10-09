require 'rails_helper'

RSpec.describe SleepRecord, type: :model do
  describe 'associations' do
    it 'belongs to user' do
      sleep_record = build(:sleep_record)
      expect(sleep_record.user).to be_present
      expect(sleep_record.user).to be_a(User)
    end

    it 'is invalid without a user' do
      sleep_record = build(:sleep_record, user: nil)
      expect(sleep_record).not_to be_valid
      expect(sleep_record.errors[:user]).to include("must exist")
    end
  end

  describe 'validations' do
    let(:user) { create(:user) }
    
    it 'is valid with valid attributes' do
      sleep_record = build(:sleep_record, user: user)
      expect(sleep_record).to be_valid
    end

    it 'is valid with only sleep_at (active sleep record)' do
      sleep_record = build(:sleep_record, :active, user: user)
      expect(sleep_record).to be_valid
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:sleep_record)).to be_valid
    end

    it 'has a valid active trait' do
      expect(build(:sleep_record, :active)).to be_valid
    end

    it 'has a valid completed trait' do
      expect(build(:sleep_record, :completed)).to be_valid
    end
  end

  describe 'attributes' do
    let(:user) { create(:user) }
    let(:sleep_time) { 8.hours.ago }
    let(:wake_time) { Time.current }
    let(:duration) { 8.hours.to_i }

    it 'can store sleep_at timestamp' do
      sleep_record = create(:sleep_record, user: user, sleep_at: sleep_time)
      expect(sleep_record.sleep_at).to be_within(1.second).of(sleep_time)
    end

    it 'can store wake_at timestamp' do
      sleep_record = create(:sleep_record, user: user, wake_at: wake_time)
      expect(sleep_record.wake_at).to be_within(1.second).of(wake_time)
    end

    it 'can store duration_seconds' do
      sleep_record = create(:sleep_record, user: user, duration_seconds: duration)
      expect(sleep_record.duration_seconds).to eq(duration)
    end

    it 'allows nil wake_at for active sleep records' do
      sleep_record = create(:sleep_record, user: user, sleep_at: sleep_time, wake_at: nil)
      expect(sleep_record.wake_at).to be_nil
    end

    it 'allows nil duration_seconds for active sleep records' do
      sleep_record = create(:sleep_record, user: user, duration_seconds: nil)
      expect(sleep_record.duration_seconds).to be_nil
    end
  end

  describe 'scopes and class methods (if any exist)' do
    let(:user) { create(:user) }
    
    before do
      # Create some test data
      @active_record = create(:sleep_record, :active, user: user)
      @completed_record = create(:sleep_record, :completed, user: user)
    end

    # Add scope tests here when scopes are implemented
    # Example:
    # it 'returns only active sleep records' do
    #   expect(SleepRecord.active).to include(@active_record)
    #   expect(SleepRecord.active).not_to include(@completed_record)
    # end
  end

  describe 'instance methods (if any exist)' do
    let(:user) { create(:user) }
    
    # Add instance method tests here when methods are implemented
    # Example:
    # describe '#duration_in_hours' do
    #   it 'returns duration in hours' do
    #     sleep_record = create(:sleep_record, duration_seconds: 3600)
    #     expect(sleep_record.duration_in_hours).to eq(1.0)
    #   end
    # end
  end

  describe 'edge cases' do
    let(:user) { create(:user) }

    it 'handles very short sleep durations' do
      sleep_record = create(:sleep_record, 
        user: user, 
        sleep_at: 1.minute.ago, 
        wake_at: Time.current, 
        duration_seconds: 60
      )
      expect(sleep_record.duration_seconds).to eq(60)
    end

    it 'handles very long sleep durations' do
      long_duration = 24.hours.to_i
      sleep_record = create(:sleep_record, 
        user: user, 
        sleep_at: 24.hours.ago, 
        wake_at: Time.current, 
        duration_seconds: long_duration
      )
      expect(sleep_record.duration_seconds).to eq(long_duration)
    end

    it 'can handle sleep records from different time zones' do
      # This test ensures the model works with different time representations
      utc_time = Time.utc(2023, 10, 1, 22, 0, 0)
      sleep_record = create(:sleep_record, user: user, sleep_at: utc_time)
      expect(sleep_record.sleep_at.utc).to eq(utc_time)
    end
  end

  describe 'data integrity' do
    let(:user) { create(:user) }

    it 'maintains referential integrity with user' do
      sleep_record = create(:sleep_record, user: user)
      expect(sleep_record.user).to eq(user)
      expect(user.sleep_records).to include(sleep_record)
    end

    it 'creates records with UUID primary keys' do
      sleep_record = create(:sleep_record, user: user)
      expect(sleep_record.id).to be_present
      expect(sleep_record.id).to match(/\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/)
    end

    it 'sets created_at and updated_at timestamps' do
      sleep_record = create(:sleep_record, user: user)
      expect(sleep_record.created_at).to be_present
      expect(sleep_record.updated_at).to be_present
      expect(sleep_record.created_at).to be_within(1.second).of(Time.current)
      expect(sleep_record.updated_at).to be_within(1.second).of(Time.current)
    end
  end
end
