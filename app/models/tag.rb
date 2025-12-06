class Tag
  include Mongoid::Document
  include Mongoid::Timestamps

  field :name, type: String
  field :is_searched, type: Boolean, default: false

  def status
    return :new if id.nil?
    return :not_searched unless is_searched
    :searched
  end

  index({ name: 1 }, { unique: true })

  has_and_belongs_to_many :quotes
end
