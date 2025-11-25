class CreateReports < ActiveRecord::Migration[8.1]
  def change
    create_table :reports do |t|
      t.references :reporter, polymorphic: true, null: false
      t.references :reported, polymorphic: true, null: false
      t.string :reason
      t.text :details
      t.string :status, default: 'pending'
      t.text :admin_notes
      t.datetime :resolved_at
      t.references :resolved_by, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
