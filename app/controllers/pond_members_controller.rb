class PondMembersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_pond
  before_action :require_creator, except: [:index]
  before_action :set_member, only: [:promote, :demote]
  
  def index
    # Allow creator and moderators to view members
    unless @pond.creator == current_user || @pond.moderator?(current_user)
      redirect_to @pond, alert: 'Not authorized to view members.'
      return
    end
    
    @members = @pond.user_ponds.includes(:user).order(is_moderator: :desc, created_at: :asc)
    @moderators = @pond.moderators
  end
  
  def promote
    if @member.user == current_user
      redirect_to pond_members_path(@pond), alert: "You cannot promote yourself."
      return
    end
    
    @member.update!(is_moderator: true)
    
    # Send notification to the new moderator
    Notification.create!(
      user: @member.user,
      title: "Moderator Promotion",
      notification_type: 'moderator_promoted',
      message: "You've been promoted to moderator of /p/#{@pond.name}",
      metadata: { pond_url: pond_path(@pond) }
    )
    
    redirect_to pond_members_path(@pond), notice: "#{@member.user.username} has been promoted to moderator."
  end
  
  def demote
    if @member.user == current_user
      redirect_to pond_members_path(@pond), alert: "You cannot demote yourself."
      return
    end
    
    @member.update!(is_moderator: false)
    
    # Send notification to the demoted user
    Notification.create!(
      user: @member.user,
      title: "Moderator Status Removed",
      notification_type: 'moderator_demoted',
      message: "You've been removed as moderator of /p/#{@pond.name}",
      metadata: { pond_url: pond_path(@pond) }
    )
    
    redirect_to pond_members_path(@pond), notice: "#{@member.user.username} has been removed as moderator."
  end
  
  private
  
  def set_pond
    @pond = Pond.find_by!(name: params[:pond_id])
  end
  
  def require_creator
    unless @pond.creator == current_user
      redirect_to @pond, alert: 'Only the pond creator can manage moderators.'
    end
  end
  
  def set_member
    @member = @pond.user_ponds.find(params[:id])
  end
end