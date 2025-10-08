class Api::V1::FriendsController < Api::V1::BaseController

  before_action :authenticate_user!

  VALID_DATE_FILTERS = ['Current Week', 'Last Week', 'Last Month'].freeze
  PAGE_SIZE = 10

  def sleep_records
    date_range = parse_date_filter
    limit = parse_limit_filter
    sleep_records = fetch_followed_users_sleep_records(date_range)

    @pagy, @records = pagy(sleep_records, limit: limit)

    render json: {
      status: "success",
      data: format_sleep_records_response(@records),
      pagination: {
        page: @pagy.page,
        limit: @pagy.limit,
        has_more: @pagy.next.present?
      }
    }
  rescue ArgumentError => e
    render json: { error: e.message }, status: :bad_request
  end

  private

  def parse_date_filter
    if params[:date_start].present? && params[:date_end].present?
      start_date = parse_date_param(:date_start)
      end_date = parse_date_param(:date_end)
      
      if start_date > end_date
        raise ArgumentError, "date_start cannot be after date_end"
      end
      
      return start_date..end_date
    elsif params[:date].present?
      unless VALID_DATE_FILTERS.include?(params[:date])
        raise ArgumentError, "Invalid date filter. Must be one of: #{VALID_DATE_FILTERS.join(', ')}"
      end
      
      return date_range_for_filter(params[:date])
    else
      return date_range_for_filter('Current Week')
    end
  end

  def parse_limit_filter
    limit = params[:limit].to_i
    return PAGE_SIZE if limit <= 0
    [limit, 100].min
  end

  def parse_date_param(param_name)
    Date.parse(params[param_name])
  rescue Date::Error
    raise ArgumentError, "Invalid #{param_name} format. Use YYYY-MM-DD"
  end

  def date_range_for_filter(filter)
    case filter
    when 'Current Week'
      Date.current.beginning_of_week..Date.current.end_of_week
    when 'Last Week'
      1.week.ago.beginning_of_week..1.week.ago.end_of_week
    when 'Last Month'
      1.month.ago.beginning_of_month..1.month.ago.end_of_month
    end
  end

  def fetch_followed_users_sleep_records(date_range)
    followed_user_ids = current_user.following.pluck(:id)
    
    if followed_user_ids.empty?
      return SleepRecord.none
    end

    SleepRecord.joins(:user)
               .where(user_id: followed_user_ids)
               .where(sleep_at: date_range.begin.beginning_of_day..date_range.end.end_of_day)
               .where.not(wake_at: nil) 
               .where.not(duration_seconds: nil)
               .order(duration_seconds: :desc)
  end

  def format_sleep_records_response(sleep_records)
    sleep_records.map do |record|
      {
        user: {
          id: record.user.id,
          name: record.user.name
        },
        sleep_at: record.sleep_at.iso8601,
        wake_at: record.wake_at.iso8601,
        duration_seconds: record.duration_seconds
      }
    end
  end
end