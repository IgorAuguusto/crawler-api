class TagService
  
  def getTag(tag)
    Tag.where(name: tag).first
  end

  def mark_tag_as_searched(tag)
    tag_record = Tag.where(name: tag).first
    return unless tag_record

    tag_record.update(is_searched: true)
  end
end
