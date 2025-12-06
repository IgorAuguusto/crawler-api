class TagService
  def get_tag(tag_name)
    Tag.find_by(name: tag_name) rescue nil
  end

  def find_or_create(tag_name)
    Tag.find_or_create_by(name: tag_name)
  end

  def mark_as_searched(tag_name)
    tag = get_tag(tag_name)
    tag.update(is_searched: true) if tag
  end

  def tag_status(tag_name)
    tag = get_tag(tag_name)
    return :new if tag.nil?
    return :not_searched unless tag.is_searched
    :searched
  end
end
