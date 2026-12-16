# Restricts Active Storage uploads to known-safe file types and a maximum size.
#
#   validates_safe_attachments :files, max_size: 25.megabytes
#   validates_safe_attachments :logo, max_size: 5.megabytes, types: SafeAttachments::IMAGE_TYPES
#
# Content types are detected by Active Storage from the file contents, so a renamed
# HTML or script file is rejected even with an innocent extension.
module SafeAttachments
  extend ActiveSupport::Concern

  IMAGE_TYPES = %w[image/png image/jpeg image/webp image/gif].freeze

  DOCUMENT_TYPES = (IMAGE_TYPES + %w[
    application/pdf
    application/rtf text/rtf
    text/plain text/csv text/markdown text/x-tex
    application/x-tex application/x-latex application/x-bibtex
    application/msword application/vnd.ms-excel application/vnd.ms-powerpoint
    application/zip application/x-zip-compressed
  ]).freeze

  # Office Open XML (docx, xlsx, pptx) and OpenDocument (odt, ods, odp).
  DOCUMENT_TYPE_PREFIXES = %w[
    application/vnd.openxmlformats-officedocument.
    application/vnd.oasis.opendocument.
  ].freeze

  def self.document_type?(content_type)
    type = content_type.to_s.downcase
    type.in?(DOCUMENT_TYPES) || DOCUMENT_TYPE_PREFIXES.any? { |prefix| type.start_with?(prefix) }
  end

  class_methods do
    def validates_safe_attachments(name, max_size:, types: nil)
      validate { validate_safe_attachments(name, max_size, types) }
    end
  end

  private

  def validate_safe_attachments(name, max_size, types)
    attached = public_send(name)
    attachments = attached.respond_to?(:attachments) ? attached.attachments : Array(attached.attachment)

    attachments.each do |attachment|
      blob = attachment.blob
      allowed = types ? blob.content_type.to_s.in?(types) : SafeAttachments.document_type?(blob.content_type)
      errors.add(name, :file_type_not_allowed, filename: blob.filename.to_s) unless allowed
      errors.add(name, :file_too_large, filename: blob.filename.to_s, size: max_size / 1.megabyte) if blob.byte_size > max_size
    end
  end
end
