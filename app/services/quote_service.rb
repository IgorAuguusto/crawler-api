class QuoteService
  def get_quotes_by_tag(tag_id)
    Tag.find(tag_id).quotes
  end

  def create_quote_with_tags(data)
    tags = data[:tags].map { |t| Tag.find_or_create_by(name: t) }

    Quote.create(
      quote: data[:quote],
      author: data[:author],
      author_about: data[:author_about],
      tags: tags
    )
  end

  def persist_new_quotes(quotes_data)
    quotes_data.map { |q| create_quote_with_tags(q) }
  end

  def filter_new_quotes(new_quotes, old_quotes)
    existing_texts = old_quotes.map(&:quote)

    new_quotes.reject do |q|
      existing_texts.include?(q[:quote])
    end
  end

end
