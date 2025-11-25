class AddDeletedContentInfoToReports < ActiveRecord::Migration[8.1]
  def change
    add_column :reports, :reported_content_snapshot, :text
  end
end
