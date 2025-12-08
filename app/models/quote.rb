class Quote
  include Mongoid::Document
  include Mongoid::Timestamps
  
  field :quote, type: String
  field :author, type: String
  field :author_about, type: String

  has_and_belongs_to_many :tags

  index({ quote: 1 }, { unique: true })

  def self.by_tag_name(name)
    tag = Tag.find_by(name: name) rescue nil
    tag ? tag.quotes : []
  end

  def self.create_with_tags!(data)
    tags = data[:tags].map { |t| Tag.find_or_create_by(name: t) }

    create!(
      quote: data[:quote],
      author: data[:author],
      author_about: data[:author_about],
      tags: tags
    )
  end

  def self.persist_many(data_array)
    data_array.map { |data| create_with_tags!(data) }
  end
end
