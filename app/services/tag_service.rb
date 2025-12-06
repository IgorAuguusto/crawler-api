class TagService
  def quotes_id_by_tag(tag)
    tag_record = Tag.where(name: tag).first
    tag_record ? tag_record.quote_ids : [] 
  end
end
