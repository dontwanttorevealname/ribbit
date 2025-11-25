require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  test "should get check_username" do
    get users_check_username_url
    assert_response :success
  end
end
