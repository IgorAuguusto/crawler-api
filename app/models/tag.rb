class Tag
  include Mongoid::Document
  include Mongoid::Timestamps

  field :name, type: String
  field :is_searched, type: Boolean, default: false

  has_and_belongs_to_many :quotes

  index({ name: 1 }, { unique: true })

  def self.fetch(name)
    find_by(name: name) rescue nil
  end

  def self.fetch_or_create(name)
    find_or_create_by(name: name) rescue nil
  end

  def self.status_for(name)
    tag = fetch(name)
    return :new if tag.nil?
    tag.status
  end

  def mark_as_searched!
    update(is_searched: true)
  end

  def status
    return :not_searched unless is_searched
    :searched
  end
end
