class CrawlerService
  BASE_URL = "https://quotes.toscrape.com"

  require 'nokogiri'
  require 'open-uri'

  def fetch_quotes(tag_to_check)
    url = "#{BASE_URL}/tag/#{tag_to_check}/"
    quotes = []
  
    doc = Nokogiri::HTML(URI.open(url))

    doc.css(".quote").each do |item|
      quote_tags = item.css(".tag").map { |t| t.text.strip }
      quote_text = item.css(".text").text.strip
      author = item.css(".author").text.strip
      author_link = item.css("a").find { |a| a['href']&.include?('/author/') }
      author_about = author_link ? BASE_URL + author_link['href'] : nil

      quotes << { quote: quote_text, author: author, author_about: author_about, tags: quote_tags }
    end
    return quotes
  end
end
