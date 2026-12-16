class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  before_validation :strip_nbsp_entities
  before_validation :extract_inline_images

  private

  # The rich text editor's output can carry &nbsp; entities from a browser
  # still running a stale cached JS bundle after a deploy; left in place
  # they make the whole paragraph unbreakable and it overflows its box.
  def strip_nbsp_entities
    self.class.columns_hash.each do |name, column|
      next unless column.type.in?([:string, :text])
      next unless attribute_changed?(name)

      value = read_attribute(name)
      next unless value.is_a?(String) && value.include?("&nbsp;")

      write_attribute(name, value.gsub("&nbsp;", " "))
    end
  end

  # Images pasted or dropped into an editor arrive as base64 text; they are stored as files
  # and the text keeps only their link.
  def extract_inline_images
    self.class.columns_hash.each do |name, column|
      next unless column.type.in?([:string, :text])
      next unless attribute_changed?(name)

      value = read_attribute(name)
      next unless InlineImages.present?(value)

      write_attribute(name, InlineImages.extract(value, user: Current.user))
    end
  end
end
