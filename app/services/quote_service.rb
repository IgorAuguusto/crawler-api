class QuoteService
  def search_quotes_by_tag(tag)
    tag_service = TagService.new
    quote_ids = tag_service.quotes_id_by_tag(tag)
    Quote.in(id: quote_ids).to_a
  end
end
