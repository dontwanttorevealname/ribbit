class Admin::ReportsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!
  before_action :set_report, only: [:show, :resolve, :dismiss]

  def index
    @reports = Report.includes(:reporter, :reported, :resolved_by)
                     .recent
    
    @pending_count = Report.pending.count
    @resolved_count = Report.where(status: ['resolved', 'dismissed']).count
  end

  def show
    @reported_content = @report.reported
    
    # Load related reports for the same content
    @related_reports = Report.where(
      reported_type: @report.reported_type,
      reported_id: @report.reported_id
    ).where.not(id: @report.id)
  end

  def resolve
    @report.resolve!(current_user, params[:admin_notes])
    
    # Delete the reported content if requested
    content_deleted = false
    if params[:delete_content] == '1' && params[:deletion_reason].present?
      content = @report.reported
      
      # Save snapshot of content before deletion
      snapshot_data = if content.is_a?(Ripple)
        {
          type: 'Ripple',
          title: content.title,
          content: content.content,
          author: content.user.username,
          pond: content.pond.name,
          created_at: content.created_at
        }
      elsif content.is_a?(Comment)
        {
          type: 'Comment',
          content: content.content,
          author: content.user.username,
          ripple_title: content.ripple.title,
          created_at: content.created_at
        }
      end
      
      # Update all reports for this content with the snapshot
      Report.where(reported_type: @report.reported_type, reported_id: @report.reported_id)
            .update_all(reported_content_snapshot: snapshot_data.to_json)
      
      if content.is_a?(Ripple)
        Notification.create_for_deleted_content(content.user, 'post', params[:deletion_reason])
        content.destroy
        content_deleted = true
      elsif content.is_a?(Comment)
        Notification.create_for_deleted_content(content.user, 'comment', params[:deletion_reason])
        content.update(content: '[deleted]', is_deleted: true)
        content_deleted = true
      end
    end
    
    # Notify the reporter that their report was resolved
    action_message = content_deleted ? "The reported content has been removed." : "Appropriate action has been taken."
    Notification.create!(
      user: @report.reporter,
      title: "Your report has been resolved",
      message: "Thank you for helping keep our community safe. #{action_message} #{params[:admin_notes].present? ? "Note: #{params[:admin_notes]}" : ''}",
      notification_type: 'report_resolved',
      metadata: { 
        report_id: @report.id,
        status: 'resolved',
        content_deleted: content_deleted
      }
    )
    
    redirect_to admin_reports_path, notice: 'Report resolved and reporter notified.'
  end

  def dismiss
    @report.dismiss!(current_user, params[:admin_notes])
    
    # Notify the reporter that their report was reviewed and dismissed
    Notification.create!(
      user: @report.reporter,
      title: "Your report has been reviewed",
      message: "Thank you for your report. After review, our moderation team determined that the content does not violate our community guidelines. #{params[:admin_notes].present? ? "Note: #{params[:admin_notes]}" : ''}",
      notification_type: 'report_resolved',
      metadata: { 
        report_id: @report.id,
        status: 'dismissed'
      }
    )
    
    redirect_to admin_reports_path, notice: 'Report dismissed and reporter notified.'
  end

  private

  def require_admin!
    redirect_to root_path, alert: 'Not authorized.' unless current_user.admin?
  end

  def set_report
    @report = Report.find(params[:id])
  end
end