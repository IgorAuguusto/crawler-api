class QuotesController < ApplicationController
  include ActionController::HttpAuthentication::Token::ControllerMethods
  # before_action :authenticate

  def show_by_tag
    service = QuoteFetchingService.new(params[:tag])
    result = service.call

    render json: result[:body], status: result[:status]
  end

  private

  def authenticate
    authenticate_or_request_with_http_token do |token, options|
      JwtService.decode(token)
    rescue JWT::ExpiredSignature
      render json: { error: 'Expired token' }, status: :unauthorized
    rescue JWT::DecodeError
      render json: { error: 'Invalid token' }, status: :unauthorized
    end
  end
end
