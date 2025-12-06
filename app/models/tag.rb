class Tag
  include Mongoid::Document
  include Mongoid::Timestamps
  
  field :name, type: String

  field :is_searched, type: Boolean, default: false
  
  index({ name: 1 }, { unique: true })

  has_and_belongs_to_many :quotes
end
