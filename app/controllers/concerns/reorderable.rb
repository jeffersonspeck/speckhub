module Reorderable
  extend ActiveSupport::Concern

  private

  def reorder_by(scope:, record:, field:, offset:, descending: false)
    records = scope.to_a
    current_index = records.index(record)
    return if current_index.nil?

    target_index = current_index + offset
    return unless target_index.between?(0, records.length - 1)

    records[current_index], records[target_index] = records[target_index], records[current_index]

    record.class.transaction do
      records.each_with_index do |item, index|
        item.update_column(field, descending ? records.length - 1 - index : index)
      end
    end
  end
end
