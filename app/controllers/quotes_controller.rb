class QuotesController < ApplicationController  
  include ActionController::HttpAuthentication::Token::ControllerMethods
  before_action :authenticate

  def show_by_tag
    tag_service = TagService.new
    quote_service = QuoteService.new
    crawler_service = CrawlerService.new

    tag_name = params[:tag]
    tag = tag_service.get_tag(tag_name)

    case tag_service.tag_status(tag_name)

    when :new
      quotes_data = crawler_service.fetch_quotes(tag_name)

      return render json: { message: "No quotes found for tag #{tag_name}" }, status: :not_found if quotes_data.empty?

      tag_service.find_or_create(tag_name)
      @quotes = quote_service.persist_new_quotes(quotes_data)

      tag_service.mark_as_searched(tag_name)

      return render json: { quotes: ActiveModelSerializers::SerializableResource.new(@quotes) }

    when :not_searched
      new_quotes = crawler_service.fetch_quotes(tag_name)
      old_quotes = quote_service.get_quotes_by_tag(tag.id)

      to_persist = quote_service.filter_new_quotes(new_quotes, old_quotes)

      quote_service.persist_new_quotes(to_persist)
      tag_service.mark_as_searched(tag_name)

      @quotes = quote_service.get_quotes_by_tag(tag.id)
      return render json: { quotes: ActiveModelSerializers::SerializableResource.new(@quotes) }

    when :searched
      @quotes = quote_service.get_quotes_by_tag(tag.id)
      return render json: { quotes: ActiveModelSerializers::SerializableResource.new(@quotes) }
    end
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
