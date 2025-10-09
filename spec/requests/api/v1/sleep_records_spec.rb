require 'swagger_helper'

RSpec.describe 'Sleep Records API', type: :request do
  path '/api/v1/sleep_records/clock_in' do
    post 'Clock In - Start a new sleep session' do
      tags 'Sleep Records'
      description 'Starts a new sleep session for a user. Only one active session allowed per user.'
      consumes 'application/json'
      produces 'application/json'

      parameter name: :'X-User-ID', in: :header, type: :string, format: :uuid, required: true,
                description: 'UUID of the user starting the sleep session'

      response '201', 'Sleep session started successfully' do
        schema '$ref' => '#/components/schemas/ClockInSuccessResponse'

        let(:'X-User-ID') { create(:user).id }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq('success')
          expect(data['data']).to have_key('id')
          expect(data['data']).to have_key('sleep_at')
        end
      end

      response '422', 'Active sleep already exists' do
        schema '$ref' => '#/components/schemas/SleepExistsErrorResponse'

        let(:'X-User-ID') do
          user = create(:user)
          user.sleep_records.create!(sleep_at: Time.current)
          user.id
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('active sleep exists')
        end
      end

      response '401', 'Unauthorized' do
        schema '$ref' => '#/components/schemas/UnauthorizedErrorResponse'

        let(:'X-User-ID') { nil }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('X-User-ID header required')
        end
      end
    end
  end

  path '/api/v1/sleep_records/clock_out' do
    patch 'Clock Out - End the active sleep session' do
      tags 'Sleep Records'
      description 'Ends the currently active sleep session for a user and calculates the duration.'
      consumes 'application/json'
      produces 'application/json'

      parameter name: :'X-User-ID', in: :header, type: :string, format: :uuid, required: true,
                description: 'UUID of the user ending the sleep session'

      response '200', 'Sleep session ended successfully' do
        schema '$ref' => '#/components/schemas/ClockOutSuccessResponse'

        let(:'X-User-ID') do
          user = create(:user)
          # Create an active sleep session
          user.sleep_records.create!(sleep_at: 1.hour.ago)
          user.id
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq('success')
          expect(data['data']).to have_key('id')
          expect(data['data']).to have_key('sleep_at')
          expect(data['data']).to have_key('wake_at')
          expect(data['data']).to have_key('duration_seconds')
          expect(data['data']['duration_seconds']).to be > 0
        end
      end

      response '404', 'No active sleep session found' do
        schema '$ref' => '#/components/schemas/NoActivSleepErrorResponse'

        let(:'X-User-ID') { create(:user).id }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('no active sleep found')
        end
      end

      response '401', 'Unauthorized' do
        schema '$ref' => '#/components/schemas/UnauthorizedErrorResponse'

        let(:'X-User-ID') { nil }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('X-User-ID header required')
        end
      end
    end
  end
  path '/api/v1/sleep_records' do
    get 'Get List of Sleep Records' do
      tags 'Sleep Records'
      description 'Retrieve a paginated list of sleep records for the current user'
      consumes 'application/json'
      produces 'application/json'

      parameter name: :'X-User-ID', in: :header, type: :string, format: :uuid, required: true,
                description: 'UUID of the user retrieving sleep records'

      response '200', 'Sleep records retrieved successfully' do
        schema '$ref' => '#/components/schemas/SleepRecordsSuccessResponse'

        let(:'X-User-ID') { create(:user).id }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq('success')
          expect(data['data']).to be_an(Array)
        end
      end

      response '401', 'Unauthorized' do
        schema '$ref' => '#/components/schemas/UnauthorizedErrorResponse'

        let(:'X-User-ID') { nil }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['error']).to eq('X-User-ID header required')
        end
      end
    end
  end
end
