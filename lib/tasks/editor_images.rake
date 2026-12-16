namespace :editor_images do
  desc "Turns base64 images saved inside text columns into stored files (DRY_RUN=1 only reports)"
  task extract_inline: :environment do
    dry_run = ENV["DRY_RUN"].present?
    connection = ActiveRecord::Base.connection
    Rails.application.eager_load!

    models = ApplicationRecord.descendants.reject(&:abstract_class?).select(&:table_exists?).uniq(&:table_name)
    total = 0

    models.each do |model|
      columns = model.columns.select { |column| column.type.in?(%i[string text]) }.map(&:name)
      columns.each do |column|
        quoted = connection.quote_column_name(column)
        scope = model.unscoped.where("#{quoted} LIKE ?", "%data:image/%")
        count = scope.count
        next if count.zero?

        puts "#{model.table_name}.#{column}: #{count}"
        total += count
        next if dry_run

        scope.find_each do |record|
          owner = record.try(:user)
          converted = InlineImages.extract(record.read_attribute(column), user: (owner if owner.is_a?(User)))
          # update_column skips validations and callbacks: only this column changes.
          record.update_column(column, converted)
        end
      end
    end

    puts dry_run ? "#{total} registros com imagens em base64 (nada foi alterado)." : "#{total} registros convertidos."
  end
end
