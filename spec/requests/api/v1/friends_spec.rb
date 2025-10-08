require 'swagger_helper'

RSpec.describe 'Friends Sleep Records API', type: :request do
  
  path '/api/v1/friends/sleep_records' do
    get 'Get sleep records of followed users' do
      tags 'Friends'
      description 'Retrieve sleep records of users that the current user follows, with filtering and sorting options'
      consumes 'application/json'
      produces 'application/json'
      
      parameter name: :'X-User-ID', in: :header, type: :string, format: :uuid, required: true,
                description: 'UUID of the current user'
      parameter name: :date, in: :query, type: :string, required: false,
                description: 'Predefined date filter',
                enum: ['Current Week', 'Last Week', 'Last Month']
      parameter name: :date_start, in: :query, type: :string, format: :date, required: false,
                description: 'Start date for custom date range (YYYY-MM-DD)'
      parameter name: :date_end, in: :query, type: :string, format: :date, required: false,
                description: 'End date for custom date range (YYYY-MM-DD)'

      parameter name: :limit, in: :query, type: :integer, required: false,
                description: 'Number of records to return (default 10, max 100)',
                default: 10
      parameter name: :page, in: :query, type: :integer, required: false,
                description: 'Page number for pagination (default 1)',
                default: 1
      
      response '200', 'Filter by Current Week' do
        schema '$ref' => '#/components/schemas/FriendsSleepRecordsResponse'
        
        let(:current_user) { create(:user) }
        let(:friend) { create(:user) }
        let(:'X-User-ID') { current_user.id }
        let(:date) { 'Current Week' }
        
        before do
          current_user.follow(friend)
        end
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq('success')
        end
      end
      
      response '200', 'Filter by Last Week' do
        schema '$ref' => '#/components/schemas/FriendsSleepRecordsResponse'
        
        let(:current_user) { create(:user) }
        let(:friend) { create(:user) }
        let(:'X-User-ID') { current_user.id }
        let(:date) { 'Last Week' }
        
        before do
          current_user.follow(friend)
        end
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq('success')
        end
      end
      
      response '200', 'Filter by Last Month' do
        schema '$ref' => '#/components/schemas/FriendsSleepRecordsResponse'
        
        let(:current_user) { create(:user) }
        let(:friend) { create(:user) }
        let(:'X-User-ID') { current_user.id }
        let(:date) { 'Last Month' }
        
        before do
          current_user.follow(friend)
        end
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq('success')
        end
      end
      
      response '200', 'Custom date range' do
        schema '$ref' => '#/components/schemas/FriendsSleepRecordsResponse'
        
        let(:current_user) { create(:user) }
        let(:friend) { create(:user) }
        let(:'X-User-ID') { current_user.id }
        let(:date_start) { '2025-10-01' }
        let(:date_end) { '2025-10-07' }
        
        before do
          current_user.follow(friend)
        end
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq('success')
        end
      end
      
      response '200', 'No followed users' do
        schema '$ref' => '#/components/schemas/FriendsSleepRecordsResponse'
        
        let(:current_user) { create(:user) }
        let(:'X-User-ID') { current_user.id }
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq('success')
          expect(data['data']).to eq([])
        end
      end

      response '200', 'Successfully retrieved friends sleep records' do
        schema '$ref' => '#/components/schemas/FriendsSleepRecordsResponse'
        
        let(:current_user) { create(:user) }
        let(:friend1) { create(:user, name: 'Bob') }
        let(:friend2) { create(:user, name: 'Charlie') }
        let(:'X-User-ID') { current_user.id }
        
        before do
          # Create follow relationships
          current_user.follow(friend1)
          current_user.follow(friend2)
          
          # Create sleep records for friends
          create(:sleep_record, 
            user: friend1,
            sleep_at: 2.days.ago.change(hour: 22, min: 30),
            wake_at: 1.day.ago.change(hour: 6, min: 45),
            duration_seconds: 29700
          )
          
          create(:sleep_record,
            user: friend2,
            sleep_at: 2.days.ago.change(hour: 23, min: 0),
            wake_at: 1.day.ago.change(hour: 6, min: 0),
            duration_seconds: 25200
          )
        end
        
        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq('success')
          expect(data['data']).to be_an(Array)
          expect(data['data'].length).to be <= 20 # Page size limit
          expect(data['pagination']).to have_key('page')
          expect(data['pagination']).to have_key('limit')
          expect(data['pagination']).to have_key('has_more')
          
          if data['data'].any?
            record = data['data'].first
            expect(record).to have_key('user')
            expect(record['user']).to have_key('id')
            expect(record['user']).to have_key('name')
            expect(record).to have_key('sleep_at')
            expect(record).to have_key('wake_at')
            expect(record).to have_key('duration_seconds')
          end
        end
      end
      
      # response '400', 'Invalid date filter' do
      #   schema '$ref' => '#/components/schemas/ErrorResponse'
        
      #   let(:current_user) { create(:user) }
      #   let(:'X-User-ID') { current_user.id }
      #   let(:date) { 'Invalid Filter' }
        
      #   run_test! do |response|
      #     data = JSON.parse(response.body)
      #     expect(data['error']).to include('Invalid date filter')
      #   end
      # end
      
      # response '400', 'Invalid date range' do
      #   schema '$ref' => '#/components/schemas/ErrorResponse'
        
      #   let(:current_user) { create(:user) }
      #   let(:'X-User-ID') { current_user.id }
      #   let(:date_start) { '2025-10-07' }
      #   let(:date_end) { '2025-10-01' }
        
      #   run_test! do |response|
      #     data = JSON.parse(response.body)
      #     expect(data['error']).to eq('date_start cannot be after date_end')
      #   end
      # end
      
      # response '400', 'Invalid date format' do
      #   schema '$ref' => '#/components/schemas/ErrorResponse'
        
      #   let(:current_user) { create(:user) }
      #   let(:'X-User-ID') { current_user.id }
      #   let(:date_start) { 'invalid-date' }
      #   let(:date_end) { '2025-10-07' }
        
      #   run_test! do |response|
      #     data = JSON.parse(response.body)
      #     expect(data['error']).to include('Invalid date_start format')
      #   end
      # end
      
      # response '404', 'Current user not found' do
      #   schema '$ref' => '#/components/schemas/ErrorResponse'
        
      #   let(:'X-User-ID') { 'invalid-uuid' }
        
      #   run_test! do |response|
      #     data = JSON.parse(response.body)
      #     expect(data['error']).to eq('User not found')
      #   end
      # end
      
      # response '401', 'Missing current user ID' do
      #   schema '$ref' => '#/components/schemas/ErrorResponse'
        
      #   let(:'X-User-ID') { nil }
        
      #   run_test! do |response|
      #     data = JSON.parse(response.body)
      #     expect(data['error']).to eq('User ID required')
      #   end
      # end
    end
  end
end