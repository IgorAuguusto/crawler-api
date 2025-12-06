class QuotesController < ApplicationController  
  
  def show_by_tag
    tag_service = TagService.new
    quote_service = QuoteService.new
    crawler_service = CrawlerService.new

    if tag_service.quotes_id_by_tag(params[:tag]).empty?
      quotes_data = crawler_service.fetch_quotes(params[:tag])
      quotes_data.empty? ? (return render json: { message: "No quotes found for tag #{params[:tag]}" }, status: :not_found) : nil

      tag = Tag.find_or_create_by(name: params[:tag])

      @quotes = quotes_data.map do |q_data|
        quote = Quote.create(
          quote: q_data[:quote],
          author: q_data[:author],
          author_about: q_data[:author_about]
        )
        quote.tags << tag
        quote
      end
    else
      @quotes = quote_service.search_quotes_by_tag(params[:tag])
    end

    render json: @quotes
end

private

  def quote_params
     params.require(:quote).permit(:quote, :author, :author_about, tag_ids: [])
  end
end
