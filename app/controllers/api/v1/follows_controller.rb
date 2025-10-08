class Api::V1::FollowsController < Api::V1::BaseController
  before_action :authenticate_user!
  before_action :find_user_followed, only: [:follow, :unfollow]

  def follow
    return render_self_follow_error if current_user == @user_to_follow

    if current_user.following?(@user_to_follow)
      render json: { error: "already following this user" }, status: :conflict
      return
    end

    current_user.follow(@user_to_follow)
    
    render json: {
      status: "success",
      data: {
        follower_id: current_user.id,
        followed_id: @user_to_follow.id,
        followed_user_name: @user_to_follow.name
      }
    }, status: :created
  end

  def unfollow
    return render_self_follow_error if current_user == @user_to_follow
    unless current_user.following?(@user_to_follow)
      render json: { error: "not following this user" }, status: :not_found
      return
    end 

    current_user.unfollow(@user_to_follow)
    render json: { status: "success" }, status: :ok
  end

  private

  def find_user_followed
    followed_id = params[:followed_id]
    
    unless followed_id.present?
      render json: { error: "followed user ID is required" }, status: :bad_request
      return
    end

    @user_to_follow = User.find(followed_id)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "user not found" }, status: :not_found
  end

  def render_self_follow_error
    render json: { error: "cannot follow/unfollow yourself" }, status: :bad_request
  end
end
