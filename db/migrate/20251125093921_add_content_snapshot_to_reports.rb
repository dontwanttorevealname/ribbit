class AddContentSnapshotToReports < ActiveRecord::Migration[8.1]
  def change
    add_column :reports, :content_snapshot, :text
    add_column :reports, :resolution_notes, :text
  end
end
