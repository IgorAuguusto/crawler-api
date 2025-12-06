class QuotesController < ApplicationController  
  def show_by_tag
    tag_service = TagService.new
    quote_service = QuoteService.new
    crawler_service = CrawlerService.new

    tag = tag_service.getTag(params[:tag])

    # 1) TAG AINDA NÃO EXISTE NO BANCO
    if tag.nil?
      quotes_data = crawler_service.fetch_quotes(params[:tag])

      if quotes_data.empty?
        return render json: { message: "No quotes found for tag #{params[:tag]}" }, status: :not_found
      end

      new_tag = Tag.create(name: params[:tag])

      @quotes = quotes_data.map do |q_data|
        tags = q_data[:tags].map { |t| Tag.find_or_create_by(name: t) }
        Quote.create(
          quote: q_data[:quote],
          author: q_data[:author],
          author_about: q_data[:author_about],
          tags: tags
        )
      end

      tag_service.mark_tag_as_searched(params[:tag])
      return render json: @quotes
    end

  # 2) TAG EXISTE, MAS AINDA NÃO FOI "SEARCHED"
  if !tag.is_searched
    new_quotes = crawler_service.fetch_quotes(params[:tag])
    old_quotes = quote_service.get_quotes_by_tag(tag.id)

    existing_texts = old_quotes.map(&:quote)

    quotes_to_persist = new_quotes.reject do |q|
      existing_texts.include?(q[:quote])
    end

    created_quotes = quotes_to_persist.map do |q_data|
      tags = q_data[:tags].map { |t| Tag.find_or_create_by(name: t) }

      Quote.create(
        quote: q_data[:quote],
        author: q_data[:author],
        author_about: q_data[:author_about],
        tags: tags
      )
    end

    tag_service.mark_tag_as_searched(params[:tag])

    @quotes = quote_service.get_quotes_by_tag(tag.id)
    return render json: @quotes
  end


    # 3) TAG EXISTE E JÁ FOI PESQUISADA
    @quotes = quote_service.get_quotes_by_tag(tag.id)
    render json: @quotes
  end

  private

  def quote_params
    params.require(:quote).permit(:quote, :author, :author_about, tag_ids: [])
  end
end
