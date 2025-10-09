require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it 'is valid with valid attributes' do
      user = build(:user)
      expect(user).to be_valid
    end

    it 'requires a name' do
      user = build(:user, name: nil)
      expect(user).not_to be_valid
      expect(user.errors[:name]).to include("can't be blank")
    end

    it 'requires a name to not be empty' do
      user = build(:user, name: "")
      expect(user).not_to be_valid
      expect(user.errors[:name]).to include("can't be blank")
    end
  end

  describe 'associations' do
    let(:user) { create(:user) }

    it 'has many sleep records' do
      sleep_record1 = create(:sleep_record, user: user)
      sleep_record2 = create(:sleep_record, user: user)
      
      expect(user.sleep_records).to include(sleep_record1, sleep_record2)
      expect(user.sleep_records.count).to eq(2)
    end

    it 'destroys associated sleep records when user is deleted' do
      sleep_record = create(:sleep_record, user: user)
      sleep_record_id = sleep_record.id
      
      user.destroy
      expect(SleepRecord.find_by(id: sleep_record_id)).to be_nil
    end

    it 'has many active follows (as follower)' do
      followed_user = create(:user)
      follow = create(:follow, follower: user, followed: followed_user)
      
      expect(user.active_follows).to include(follow)
    end

    it 'has many passive follows (as followed)' do
      follower_user = create(:user)
      follow = create(:follow, follower: follower_user, followed: user)
      
      expect(user.passive_follows).to include(follow)
    end

    it 'has many following users through active follows' do
      followed_user1 = create(:user)
      followed_user2 = create(:user)
      create(:follow, follower: user, followed: followed_user1)
      create(:follow, follower: user, followed: followed_user2)
      
      expect(user.following).to include(followed_user1, followed_user2)
      expect(user.following.count).to eq(2)
    end

    it 'has many followers through passive follows' do
      follower1 = create(:user)
      follower2 = create(:user)
      create(:follow, follower: follower1, followed: user)
      create(:follow, follower: follower2, followed: user)
      
      expect(user.followers).to include(follower1, follower2)
      expect(user.followers.count).to eq(2)
    end

    it 'destroys associated follows when user is deleted' do
      other_user = create(:user)
      follow1 = create(:follow, follower: user, followed: other_user)
      follow2 = create(:follow, follower: other_user, followed: user)
      
      user.destroy
      expect(Follow.find_by(id: follow1.id)).to be_nil
      expect(Follow.find_by(id: follow2.id)).to be_nil
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:user)).to be_valid
    end

    it 'creates users with unique names' do
      user1 = create(:user)
      user2 = create(:user)
      expect(user1.name).not_to eq(user2.name)
    end
  end

  describe '#follow' do
    let(:user) { create(:user) }
    let(:other_user) { create(:user) }

    it 'allows a user to follow another user' do
      user.follow(other_user)
      expect(user.following?(other_user)).to be true
      expect(user.following).to include(other_user)
    end

    it 'prevents a user from following themselves' do
      user.follow(user)
      expect(user.following?(user)).to be false
      expect(user.following).not_to include(user)
    end

    it 'prevents duplicate follows' do
      user.follow(other_user)
      user.follow(other_user) # Try to follow again
      
      expect(user.following.count).to eq(1)
      expect(Follow.where(follower: user, followed: other_user).count).to eq(1)
    end

    it 'creates a Follow record in the database' do
      expect { user.follow(other_user) }.to change(Follow, :count).by(1)
    end
  end

  describe '#following?' do
    let(:user) { create(:user) }
    let(:followed_user) { create(:user) }
    let(:not_followed_user) { create(:user) }

    before do
      user.follow(followed_user)
    end

    it 'returns true when user is following the other user' do
      expect(user.following?(followed_user)).to be true
    end

    it 'returns false when user is not following the other user' do
      expect(user.following?(not_followed_user)).to be false
    end

    it 'returns false when checking if user follows themselves' do
      expect(user.following?(user)).to be false
    end
  end

  describe '#unfollow' do
    let(:user) { create(:user) }
    let(:followed_user) { create(:user) }

    before do
      user.follow(followed_user)
    end

    it 'allows a user to unfollow another user' do
      user.unfollow(followed_user)
      expect(user.following?(followed_user)).to be false
      expect(user.following).not_to include(followed_user)
    end

    it 'removes the Follow record from the database' do
      expect { user.unfollow(followed_user) }.to change(Follow, :count).by(-1)
    end

    it 'does nothing if user is not following the other user' do
      not_followed_user = create(:user)
      expect { user.unfollow(not_followed_user) }.not_to change(Follow, :count)
    end
  end

  describe 'follow relationships integration' do
    let(:alice) { create(:user, name: "Alice") }
    let(:bob) { create(:user, name: "Bob") }
    let(:charlie) { create(:user, name: "Charlie") }

    it 'handles complex follow relationships' do
      # Alice follows Bob and Charlie
      alice.follow(bob)
      alice.follow(charlie)
      
      # Bob follows Charlie
      bob.follow(charlie)
      
      # Charlie follows Alice
      charlie.follow(alice)

      # Test Alice's relationships
      expect(alice.following).to contain_exactly(bob, charlie)
      expect(alice.followers).to contain_exactly(charlie)
      
      # Test Bob's relationships
      expect(bob.following).to contain_exactly(charlie)
      expect(bob.followers).to contain_exactly(alice)
      
      # Test Charlie's relationships
      expect(charlie.following).to contain_exactly(alice)
      expect(charlie.followers).to contain_exactly(alice, bob)
    end

    it 'maintains relationship consistency after unfollowing' do
      alice.follow(bob)
      bob.follow(alice)
      
      # Both follow each other
      expect(alice.following?(bob)).to be true
      expect(bob.following?(alice)).to be true
      
      # Alice unfollows Bob
      alice.unfollow(bob)
      
      # Only Bob still follows Alice
      expect(alice.following?(bob)).to be false
      expect(bob.following?(alice)).to be true
      expect(alice.followers).to include(bob)
      expect(bob.following).to include(alice)
    end
  end

  describe 'data integrity' do
    it 'creates users with UUID primary keys' do
      user = create(:user)
      expect(user.id).to be_present
      expect(user.id).to match(/\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/)
    end

    it 'sets created_at and updated_at timestamps' do
      user = create(:user)
      expect(user.created_at).to be_present
      expect(user.updated_at).to be_present
      expect(user.created_at).to be_within(1.second).of(Time.current)
      expect(user.updated_at).to be_within(1.second).of(Time.current)
    end
  end

  describe 'edge cases' do
    let(:user) { create(:user) }

    it 'handles names with special characters' do
      user = create(:user, name: "José María O'Connor")
      expect(user).to be_valid
      expect(user.name).to eq("José María O'Connor")
    end

    it 'handles very long names' do
      long_name = "A" * 255
      user = build(:user, name: long_name)
      expect(user).to be_valid
    end

    it 'handles following/unfollowing non-existent relationships gracefully' do
      other_user = create(:user)
      
      # Try to unfollow someone not being followed
      expect { user.unfollow(other_user) }.not_to raise_error
      expect(user.following?(other_user)).to be false
    end
  end
end
