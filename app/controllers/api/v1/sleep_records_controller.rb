class Api::V1::SleepRecordsController < Api::V1::BaseController
  before_action :authenticate_user!

  PAGE_SIZE = 10
  
  def index
    limit = parse_limit_filter
    sleep_records = current_user.sleep_records.order(created_at: :desc)
    @pagy, @records = pagy(sleep_records, limit: limit)

    render json: {
      status: "success",
      data: @records.map { |record| record.as_json(only: [:id, :sleep_at, :wake_at, :duration_seconds]) },
      pagination: {
        page: @pagy.page,
        limit: @pagy.limit,
        has_more: @pagy.next.present?
      }
    }
  end

  def clock_in
    active_sleep = current_user.sleep_records.find_by(wake_at: nil)
    if active_sleep
      render json: { error: "active sleep exists" }, status: :unprocessable_entity
      return
    end

    sleep_record = current_user.sleep_records.build(sleep_at: Time.current)
    if sleep_record.save
      render json: {
        status: "success",
        data: {
          id: sleep_record.id,
          sleep_at: sleep_record.sleep_at&.iso8601
        }
      }, status: :created
    else
      render json: { error: sleep_record.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def clock_out
    active_sleep = current_user.sleep_records.find_by(wake_at: nil)
    if active_sleep.nil?
      render json: { error: "no active sleep found" }, status: :not_found
      return
    end

    active_sleep.wake_at = Time.current
    active_sleep.duration_seconds = (active_sleep.wake_at - active_sleep.sleep_at).to_i

    if active_sleep.save
      render json: {
        status: "success",
        data: {
          id: active_sleep.id,
          sleep_at: active_sleep.sleep_at&.iso8601,
          wake_at: active_sleep.wake_at&.iso8601,
          duration_seconds: active_sleep.duration_seconds
        }
      }, status: :ok
    else
      render json: { error: active_sleep.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private
  def parse_limit_filter
    limit = params[:limit].to_i
    return PAGE_SIZE if limit <= 0
    [ limit, 100 ].min
  end
end
