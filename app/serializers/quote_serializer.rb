class QuoteSerializer < ActiveModel::Serializer
  attributes :quote, :author, :author_about, :tags

  def tags
    object.tags.pluck(:name)
  end
end
