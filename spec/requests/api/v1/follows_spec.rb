require 'swagger_helper'

RSpec.describe 'Follows API', type: :request do
  
  path '/api/v1/follows/follow' do
    post 'Follow a user' do
      tags 'Follows'
      description 'Follow another user to see their sleep records'
      consumes 'application/json'
      produces 'application/json'
      
      parameter name: :'X-User-ID', in: :header, type: :string, format: :uuid, required: true,
                description: 'UUID of the user who wants to follow someone'
      parameter name: :followed_id, in: :query, type: :string, format: :uuid, required: true,
                description: 'UUID of the user to follow'
      
      response '201', 'Successfully followed user' do
        schema '$ref' => '#/components/schemas/FollowSuccessResponse'
        
        let(:follower) { create(:user) }
        let(:user_to_follow) { create(:user) }
        let(:'X-User-ID') { follower.id }
        let(:followed_id) { user_to_follow.id }
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq('success')
          expect(data['data']['follower_id']).to eq(follower.id)
          expect(data['data']['followed_id']).to eq(user_to_follow.id)
          expect(data['data']['followed_user_name']).to eq(user_to_follow.name)
        end
      end
      
      response '409', 'Already following this user' do
        schema '$ref' => '#/components/schemas/AlreadyFollowErrorResponse'
        
        let(:follower) { create(:user) }
        let(:user_to_follow) { create(:user) }
        let(:'X-User-ID') { follower.id }
        let(:followed_id) { user_to_follow.id }
        
        before do
          follower.follow(user_to_follow)
        end
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('already following this user')
        end
      end
      
      response '400', 'Cannot follow yourself' do
        schema '$ref' => '#/components/schemas/CantFollowYourselfErrorResponse'
        
        let(:user) { create(:user) }
        let(:'X-User-ID') { user.id }
        let(:followed_id) { user.id }
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('cannot follow/unfollow yourself')
        end
      end
      
      response '400', 'Missing followed user ID' do
        schema '$ref' => '#/components/schemas/FollowedUserRequiredErrorResponse'
        
        let(:'X-User-ID') { create(:user).id }
        let(:followed_id) { nil }
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('followed user ID is required')
        end
      end
      
      response '404', 'User to follow not found' do
        schema '$ref' => '#/components/schemas/UserNotFoundErrorResponse'
        
        let(:'X-User-ID') { create(:user).id }
        let(:followed_id) { 'invalid-uuid' }
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('user not found')
        end
      end

      response '401', 'Unauthorized' do
        schema '$ref' => '#/components/schemas/UnauthorizedErrorResponse'

        let(:'X-User-ID') { 'invalid-uuid' }
        let(:followed_id) { create(:user).id }
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('unauthorized')
        end
      end
    end
  end
  
  path '/api/v1/follows/unfollow/{followed_id}' do
    delete 'Unfollow a user' do
      tags 'Follows'
      description 'Unfollow a user to stop seeing their sleep records'
      consumes 'application/json'
      produces 'application/json'
      
      parameter name: :'X-User-ID', in: :header, type: :string, format: :uuid, required: true,
                description: 'UUID of the user who wants to unfollow someone'
      parameter name: :followed_id, in: :path, type: :string, format: :uuid, required: true,
                description: 'UUID of the user to unfollow'
      
      response '200', 'Successfully unfollowed user' do
        schema '$ref' => '#/components/schemas/UnfollowSuccessResponse'
        
        let(:follower) { create(:user) }
        let(:user_to_unfollow) { create(:user) }
        let(:'X-User-ID') { follower.id }
        let(:followed_id) { user_to_unfollow.id }
        
        before do
          follower.follow(user_to_unfollow)
        end
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq('success')
        end
      end
      
      response '400', 'Cannot unfollow yourself' do
        schema '$ref' => '#/components/schemas/CantFollowYourselfErrorResponse'
        
        let(:user) { create(:user) }
        let(:'X-User-ID') { user.id }
        let(:followed_id) { user.id }
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('cannot follow/unfollow yourself')
        end
      end
      
      response '404', 'User to unfollow not found' do
        schema '$ref' => '#/components/schemas/UserNotFoundErrorResponse'
        
        let(:'X-User-ID') { create(:user).id }
        let(:followed_id) { 'invalid-uuid' }
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('user not found')
        end
      end

      response '401', 'Unauthorized' do
        schema '$ref' => '#/components/schemas/UnauthorizedErrorResponse'

        let(:'X-User-ID') { 'invalid-uuid' }
        let(:followed_id) { create(:user).id }
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('unauthorized')
        end
      end
    end
  end
end