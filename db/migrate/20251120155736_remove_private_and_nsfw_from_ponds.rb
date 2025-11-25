class RemovePrivateAndNsfwFromPonds < ActiveRecord::Migration[8.1]
  def change
    remove_column :ponds, :is_private, :boolean
    remove_column :ponds, :is_nsfw, :boolean
  end
end
