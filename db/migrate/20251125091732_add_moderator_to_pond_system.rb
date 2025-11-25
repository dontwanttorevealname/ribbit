class AddModeratorToPondSystem < ActiveRecord::Migration[8.1]
  def change
    # Add is_moderator flag to user_ponds join table
    add_column :user_ponds, :is_moderator, :boolean, default: false, null: false
    add_index :user_ponds, [:pond_id, :is_moderator]
    
    # Add pond_id to reports for community-specific reports
    add_reference :reports, :pond, foreign_key: true, null: true
  end
end