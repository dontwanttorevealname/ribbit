class AddRulesToPonds < ActiveRecord::Migration[8.1]
  def change
    add_column :ponds, :rules, :text
  end
end
