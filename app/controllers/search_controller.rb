class SearchController < ApplicationController
  def index
    @query = params[:q]
    
    if @query.present?
      search_term = "%#{@query}%"
      
      @ripples = Ripple.includes(:user, :pond)
                       .where("title ILIKE ? OR content ILIKE ?", search_term, search_term)
                       .order(created_at: :desc)
                       .limit(20)
      
      @comments = Comment.includes(:user, :ripple)
                        .where("content ILIKE ?", search_term)
                        .order(created_at: :desc)
                        .limit(20)
      
      @ponds = Pond.where("name ILIKE ? OR description ILIKE ?", search_term, search_term)
                   .order(created_at: :desc)
                   .limit(20)
      
      @users = User.where("username ILIKE ? OR bio ILIKE ?", search_term, search_term)
                   .order(created_at: :desc)
                   .limit(20)
      
      @total_results = @ripples.count + @comments.count + @ponds.count + @users.count
    else
      @ripples = []
      @comments = []
      @ponds = []
      @users = []
      @total_results = 0
    end
  end
end
