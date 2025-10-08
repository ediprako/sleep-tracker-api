class Api::V1::SleepRecordsController < ApplicationController
  before_action :authenticate_user!
  def clock_in
    active_sleep = current_user.sleep_records.find_by(wake_at: nil)
    if active_sleep
      render json: { error: "active sleep session exists" }, status: :unprocessable_entity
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
      render json: { error: "no active sleep session found" }, status: :not_found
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

  def current_user
    @current_user ||= User.find_by(id: request.headers["X-User-ID"])
  end

  def authenticate_user!
    unless request.headers["X-User-ID"].present?
      render json: { error: "X-User-ID header required" }, status: :unauthorized
      return false
    end

    render json: { error: "unauthorized" }, status: :unauthorized unless current_user
  end
end
