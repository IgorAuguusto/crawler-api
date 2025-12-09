class UpdateQuotesJob
  include Sidekiq::Job

  def perform
    crawler = CrawlerService.new

    Rails.logger.info "Executing UpdateQuotesJob..."

    Tag.all.each do |tag|
      next if Tag.status_for(tag.name) == :not_searched
      incoming_data = crawler.fetch_quotes(tag.name)

      existing = tag.quotes.to_a
      existing_texts = existing.map(&:quote)

      new_only = incoming_data.reject do |q|
        existing_texts.include?(q[:quote])
      end

      Quote.persist_many(new_only)
    end

    Rails.logger.info "UpdateQuotesJob completed."
  end
end
