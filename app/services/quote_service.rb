class QuoteService
  def get_quotes_by_tag(tag_id)
    Tag.find(tag_id).quotes
  end
end
