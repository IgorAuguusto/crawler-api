class QuoteFetchingService
  def initialize(tag_name)
    @tag_name = tag_name
    @crawler = CrawlerService.new
  end

  def call
    status = Tag.status_for(@tag_name)
    tag = Tag.fetch(@tag_name)

    case status
    when :new
      handle_new_tag
    when :not_searched
      handle_not_searched(tag)
    when :searched
      handle_searched(tag)
    end
  end

  private

  def handle_new_tag
    quotes_data = @crawler.fetch_quotes(@tag_name)

    return response_not_found if quotes_data.blank?

    tag = Tag.fetch_or_create(@tag_name)
    saved = Quote.persist_many(quotes_data)

    tag.mark_as_searched!

    response_ok(saved)
  end

  def handle_not_searched(tag)
    incoming = @crawler.fetch_quotes(@tag_name)

    existing = Quote.by_tag_name(@tag_name)

    new_only = filter_new(incoming, existing)

    Quote.persist_many(new_only)

    tag.mark_as_searched!

    all_quotes = Quote.by_tag_name(@tag_name)

    response_ok(all_quotes)
  end

  def handle_searched(tag)
    quotes = Quote.by_tag_name(@tag_name)
    response_ok(quotes)
  end

  def filter_new(incoming, existing)
    existing_texts = existing.map(&:quote)

    incoming.reject { |q| existing_texts.include?(q[:quote]) }
  end

  def response_ok(quotes)
    {
      status: :ok,
      body: { quotes: serialize(quotes) }
    }
  end

  def response_not_found
    {
      status: :not_found,
      body: { message: "No quotes found for tag #{@tag_name}" }
    }
  end

  def serialize(quotes)
    ActiveModelSerializers::SerializableResource.new(quotes)
  end
end
