class StripNbspEntitiesSavedByRichTextEditor < ActiveRecord::Migration[8.1]
  SKIPPED_TABLES = %w[schema_migrations ar_internal_metadata].freeze

  def up
    connection.tables.each do |table|
      next if SKIPPED_TABLES.include?(table)

      text_columns = connection.columns(table).select { |c| c.type.in?([:string, :text]) }.map(&:name)
      next if text_columns.empty?

      text_columns.each do |column|
        execute <<~SQL
          UPDATE #{connection.quote_table_name(table)}
          SET #{connection.quote_column_name(column)} = REPLACE(#{connection.quote_column_name(column)}, '&nbsp;', ' ')
          WHERE #{connection.quote_column_name(column)} LIKE '%&nbsp;%'
        SQL
      end
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
