class UpdateQuotesWorker
  include Sidekiq::Worker

  def perform
    tag_service = TagService.new
    quote_service = QuoteService.new
    crawler_service = CrawlerService.new

    Tag.all.each do |tag|
  
      new_quotes_data = crawler_service.fetch_quotes(tag.name)

      next if new_quotes_data.empty?

      old_quotes = quote_service.get_quotes_by_tag(tag.id)
      existing_texts = old_quotes.map(&:quote)
      
      quotes_to_persist = new_quotes_data.reject do |q|
        existing_texts.include?(q[:quote])
      end

      quotes_to_persist.each do |q_data|
        quote_service.create_quote_with_tags(q_data)
      end

      tag.update(is_searched: true)
    end
  end
end
