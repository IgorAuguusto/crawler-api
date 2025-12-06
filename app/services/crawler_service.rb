class CrawlerService
  BASE_URL = "https://quotes.toscrape.com"

  require 'nokogiri'
  require 'open-uri'

  def fetch_quotes(tag_to_check)
    doc = Nokogiri::HTML(URI.open(BASE_URL))
    quotes = []

    doc.css(".quote").each do |item|
      quote_tags = item.css(".tag").map { |t| t.text.strip }

      next unless quote_tags.include?(tag_to_check)

      quote_text = item.css(".text").text.strip
      author = item.css(".author").text.strip
      author_about = BASE_URL + item.css("a").first['href']

      quotes << { quote: quote_text, author: author, author_about: author_about, tags: quote_tags }
    end

    puts "------------------------------------------------------------"
    puts quotes.inspect
    puts "------------------------------------------------------------"

    quotes
  end
end
