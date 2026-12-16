# Assigning to a has_many_attached replaces the whole list, and a multiple file field always
# submits at least a blank value, so saving an edit form as is would drop the stored files.
module AttachmentMerging
  extend ActiveSupport::Concern

  private

  # The list to assign: stored files not marked for removal, then the new uploads.
  def merged_attachments(record, name, form_params)
    removed_ids = Array(form_params["remove_#{name}"]).map(&:to_i)
    kept = record.public_send(name).attachments.reject { |attachment| attachment.id.in?(removed_ids) }
    kept.map { |attachment| attachment.blob.signed_id } + Array(form_params[name]).compact_blank
  end
end
