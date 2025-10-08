class User < ApplicationRecord
  validates :name, presence: true

  has_many :sleep_records, dependent: :destroy
  has_many :active_follows, class_name: "Follow", foreign_key: "follower_id", dependent: :destroy
  has_many :passive_follows, class_name: "Follow", foreign_key: "followed_id", dependent: :destroy
  has_many :following, through: :active_follows, source: :followed
  has_many :followers, through: :passive_follows, source: :follower

  def follow(followed_user)
    return if self == followed_user || following?(followed_user)
    following << followed_user
  end

  def following?(followed_user)
    following.include?(followed_user)
  end

  def unfollow(followed_user)
    following.delete(followed_user)
  end
end
