class Notification < ApplicationRecord
  belongs_to :user

  TYPES = {
    post_deleted: 'post_deleted',
    comment_deleted: 'comment_deleted',
    report_resolved: 'report_resolved',
    report_received: 'report_received',
    report_dismissed: 'report_dismissed',
    moderator_promoted: 'moderator_promoted',
    moderator_demoted: 'moderator_demoted'
  }.freeze

  validates :title, presence: true
  validates :message, presence: true
  validates :notification_type, presence: true, inclusion: { in: TYPES.values }

  scope :unread, -> { where(read: false) }
  scope :recent, -> { order(created_at: :desc) }

  def mark_as_read!
    update(read: true)
  end

  def self.create_for_deleted_content(user, content_type, deletion_reason)
    create!(
      user: user,
      title: "Your #{content_type} was removed",
      message: "Your #{content_type} was removed by an administrator for the following reason: #{deletion_reason}",
      notification_type: content_type == 'post' ? TYPES[:post_deleted] : TYPES[:comment_deleted],
      metadata: { 
        deletion_reason: deletion_reason,
        deleted_at: Time.current
      }
    )
  end
end