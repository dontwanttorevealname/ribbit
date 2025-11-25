module ApplicationHelper
  def admin_badge(user)
    if user.admin?
      content_tag(:span, class: 'text-danger ms-1', title: 'Admin') do
        content_tag(:i, '', class: 'bi bi-shield-fill-check')
      end
    end
  end
  
  def username_with_admin_badge(user)
    content_tag(:span) do
      user.username + (admin_badge(user) || '')
    end
  end
end
