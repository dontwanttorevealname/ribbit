class HomeController < ApplicationController
  def index
    @sort = params[:sort] || 'hot'
    
    @ripples = case @sort
    when 'new'
      Ripple.includes(:user, :pond, :votes)
            .recent
            .limit(20)
    when 'top'
      Ripple.includes(:user, :pond, :votes)
            .order(Arel.sql('(upvote_count - downvote_count) DESC'))
            .limit(20)
    when 'hot'
      # Hot algorithm: recent posts with high scores
      Ripple.includes(:user, :pond, :votes)
            .where('created_at > ?', 7.days.ago)
            .order(Arel.sql('(upvote_count - downvote_count) * (1.0 / (EXTRACT(EPOCH FROM (NOW() - created_at)) / 3600 + 2)) DESC'))
            .limit(20)
    else
      Ripple.includes(:user, :pond, :votes)
            .recent
            .limit(20)
    end
    
    @popular_ponds = Pond.left_joins(:users)
                         .group(:id)
                         .order('COUNT(users.id) DESC')
                         .limit(5)
  end
end
