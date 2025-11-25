class Report < ApplicationRecord
  belongs_to :reporter, polymorphic: true
  belongs_to :reported, polymorphic: true, optional: true
  belongs_to :resolved_by, class_name: 'User', optional: true
  belongs_to :pond, optional: true

  REASONS = {
    spam: 'Spam',
    harassment: 'Harassment',
    hate_speech: 'Hate Speech',
    violence: 'Violence or Threats',
    misinformation: 'Misinformation',
    inappropriate: 'Inappropriate Content',
    copyright: 'Copyright Violation',
    community_rules: 'Breaking Community Rules',
    other: 'Other'
  }.freeze

  STATUSES = {
    pending: 'pending',
    reviewed: 'reviewed',
    resolved: 'resolved',
    dismissed: 'dismissed'
  }.freeze

  validates :reason, presence: true, inclusion: { in: REASONS.keys.map(&:to_s) }
  validates :status, presence: true, inclusion: { in: STATUSES.values }

  scope :pending, -> { where(status: STATUSES[:pending]) }
  scope :recent, -> { order(created_at: :desc) }
  scope :community_reports, -> { where(reason: 'community_rules') }
  scope :site_wide_reports, -> { where.not(reason: 'community_rules') }

  def resolve!(admin, notes = nil)
    update!(
      status: STATUSES[:resolved],
      resolved_by: admin,
      resolved_at: Time.current,
      admin_notes: notes
    )
  end

  def dismiss!(admin, notes = nil)
    update!(
      status: STATUSES[:dismissed],
      resolved_by: admin,
      resolved_at: Time.current,
      admin_notes: notes
    )
  end

  def reported_content
    reported
  end

  def is_community_report?
    reason == 'community_rules'
  end
end