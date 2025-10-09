require 'rails_helper'

RSpec.describe Follow, type: :model do
  let(:user1) { create(:user) }
  let(:user2) { create(:user) }

  describe 'associations' do
    it 'belongs to follower' do
      association = described_class.reflect_on_association(:follower)
      expect(association.macro).to eq :belongs_to
      expect(association.class_name).to eq 'User'
    end

    it 'belongs to followed' do
      association = described_class.reflect_on_association(:followed)
      expect(association.macro).to eq :belongs_to
      expect(association.class_name).to eq 'User'
    end
  end

  describe 'validations' do
    subject { build(:follow, follower: user1, followed: user2) }

    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    describe 'follower_id' do
      it 'is required' do
        subject.follower_id = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:follower_id]).to include("can't be blank")
      end
    end

    describe 'followed_id' do
      it 'is required' do
        subject.followed_id = nil
        expect(subject).not_to be_valid
        expect(subject.errors[:followed_id]).to include("can't be blank")
      end
    end

    describe 'uniqueness validation' do
      it 'validates uniqueness of follower_id scoped to followed_id' do
        create(:follow, follower: user1, followed: user2)
        duplicate_follow = build(:follow, follower: user1, followed: user2)
        
        expect(duplicate_follow).not_to be_valid
        expect(duplicate_follow.errors[:follower_id]).to include('has already been taken')
      end

      it 'allows the same user to follow different users' do
        user3 = create(:user)
        create(:follow, follower: user1, followed: user2)
        another_follow = build(:follow, follower: user1, followed: user3)
        
        expect(another_follow).to be_valid
      end

      it 'allows different users to follow the same user' do
        user3 = create(:user)
        create(:follow, follower: user1, followed: user2)
        another_follow = build(:follow, follower: user3, followed: user2)
        
        expect(another_follow).to be_valid
      end
    end

    describe 'self-follow validation' do
      it 'does not allow a user to follow themselves' do
        self_follow = build(:follow, follower: user1, followed: user1)
        
        expect(self_follow).not_to be_valid
        expect(self_follow.errors[:followed_id]).to include('cannot follow yourself')
      end
    end
  end

  describe 'database constraints' do
    it 'has the correct foreign key constraints' do
      follow = create(:follow, follower: user1, followed: user2)
      
      expect(follow.follower_id).to eq(user1.id)
      expect(follow.followed_id).to eq(user2.id)
      expect(follow.follower).to eq(user1)
      expect(follow.followed).to eq(user2)
    end
  end

  describe 'creating follows' do
    it 'can be created with valid users' do
      expect {
        create(:follow, follower: user1, followed: user2)
      }.to change(Follow, :count).by(1)
    end

    it 'updates the user associations correctly' do
      follow = create(:follow, follower: user1, followed: user2)
      
      expect(user1.following).to include(user2)
      expect(user2.followers).to include(user1)
    end
  end

  describe 'destroying follows' do
    let!(:follow) { create(:follow, follower: user1, followed: user2) }

    it 'can be destroyed' do
      expect {
        follow.destroy
      }.to change(Follow, :count).by(-1)
    end

    it 'updates the user associations when destroyed' do
      follow.destroy
      
      expect(user1.reload.following).not_to include(user2)
      expect(user2.reload.followers).not_to include(user1)
    end
  end
end
