class AddUniqueIndexToUserEmail < ActiveRecord::Migration[8.1]
  def change
    # First remove the non-unique index
    remove_index :users, :email if index_exists?(:users, :email)
    
    # Add unique index
    add_index :users, :email, unique: true
  end
end