class PondReportsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_pond
  before_action :require_moderator
  before_action :set_report, only: [:show, :resolve, :dismiss]
  
  def index
    # Show only community rule violation reports for this pond
    @reports = @pond.reports
                    .community_reports
                    .pending
                    .includes(:reporter, :reported)
                    .recent
  end
  
  def show
    # Direct link to the reported content
    @content = @report.reported
    
    # If content was deleted, show from snapshot
    if @content.nil? && @report.content_snapshot.present?
      @content_deleted = true
      @content_data = JSON.parse(@report.content_snapshot)
    end
  end
  
  def resolve
    @report.resolve!(current_user, params[:notes])
    
    # Notify reporter
    if @report.reporter_type == 'User'
      Notification.create!(
        user: User.find(@report.reporter_id),
        title: "Report Resolved",
        notification_type: 'report_resolved',
        message: "Your report in /p/#{@pond.name} has been resolved by a moderator",
        metadata: { pond_url: pond_path(@pond) }
      )
    end
    
    redirect_to pond_reports_path(@pond), notice: "Report has been resolved."
  end
  
  def dismiss
    @report.dismiss!(current_user, params[:notes])
    
    # Notify reporter
    if @report.reporter_type == 'User'
      Notification.create!(
        user: User.find(@report.reporter_id),
        title: "Report Dismissed",
        notification_type: 'report_dismissed',
        message: "Your report in /p/#{@pond.name} has been reviewed and dismissed by a moderator",
        metadata: { pond_url: pond_path(@pond) }
      )
    end
    
    redirect_to pond_reports_path(@pond), notice: "Report has been dismissed."
  end
  
  private
  
  def set_pond
    @pond = Pond.find_by!(name: params[:pond_id])
  end
  
  def require_moderator
    unless @pond.can_moderate?(current_user)
      redirect_to @pond, alert: 'You must be a moderator to view reports.'
    end
  end
  
  def set_report
    @report = @pond.reports.find(params[:id])
  end
end