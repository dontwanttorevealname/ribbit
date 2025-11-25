class RenameCommentCountToCommentsCountInRipples < ActiveRecord::Migration[8.1]
  def change
    rename_column :ripples, :comment_count, :comments_count
  end
end
