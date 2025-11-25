class ReportsController < ApplicationController
  before_action :authenticate_user!

  def create
    @reported = find_reported
    
    if @reported.nil?
      redirect_back(fallback_location: root_path, alert: 'Invalid report target.')
      return
    end

    # Determine the pond for this content
    pond = nil
    if @reported.is_a?(Ripple)
      pond = @reported.pond
    elsif @reported.is_a?(Comment)
      pond = @reported.ripple.pond
    end

    # Check if user already reported this content
    existing_report = current_user.submitted_reports.find_by(
      reported_type: @reported.class.name,
      reported_id: @reported.id
    )

    if existing_report
      redirect_back(fallback_location: root_path, alert: 'You have already reported this content.')
      return
    end

    @report = current_user.submitted_reports.build(
      reported: @reported,
      reason: params[:reason],
      details: params[:details],
      pond: pond
    )

    if @report.save
      # Create content snapshot in case it gets deleted
      content_snapshot = {
        type: @reported.class.name,
        content: @reported.attributes,
        author: @reported.user.username
      }
      @report.update(content_snapshot: content_snapshot.to_json)
      
      # For community rule violations, notify pond moderators
      if params[:reason] == 'community_rules' && pond
        # Get direct link to reported content
        content_url = if @reported.is_a?(Ripple)
          ripple_url(@reported)
        elsif @reported.is_a?(Comment)
          ripple_url(@reported.ripple, anchor: "comment-#{@reported.id}")
        end
        
        # Notify pond creator and moderators
        ([pond.creator] + pond.moderators).uniq.compact.each do |moderator|
          Notification.create!(
            user: moderator,
            title: "Community rule violation reported in /p/#{pond.name}",
            message: "A #{@reported.class.name.downcase} has been reported for breaking community rules",
            notification_type: 'report_received',
            metadata: { 
              report_id: @report.id, 
              pond_id: pond.id,
              content_url: content_url
            }
          )
        end
        
        redirect_back(fallback_location: root_path, notice: 'Thank you for your report. The community moderators will review it.')
      else
        # For site-wide violations, notify site admins
        User.where(is_admin: true).each do |admin|
          Notification.create!(
            user: admin,
            title: "New report received",
            message: "A #{@reported.class.name.downcase} has been reported for: #{Report::REASONS[params[:reason].to_sym]}",
            notification_type: 'report_received',
            metadata: { report_id: @report.id }
          )
        end
        
        redirect_back(fallback_location: root_path, notice: 'Thank you for your report. Our team will review it.')
      end
    else
      redirect_back(fallback_location: root_path, alert: 'Error submitting report: ' + @report.errors.full_messages.join(', '))
    end
  end

  private

  def find_reported
    if params[:ripple_id]
      Ripple.find_by(id: params[:ripple_id])
    elsif params[:comment_id]
      Comment.find_by(id: params[:comment_id])
    else
      nil
    end
  end
end