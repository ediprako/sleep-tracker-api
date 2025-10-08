class Api::V1::BaseController < ApplicationController
  include Pagy::Backend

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
