require "test_helper"

class PondsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get ponds_index_url
    assert_response :success
  end

  test "should get show" do
    get ponds_show_url
    assert_response :success
  end

  test "should get new" do
    get ponds_new_url
    assert_response :success
  end

  test "should get create" do
    get ponds_create_url
    assert_response :success
  end

  test "should get join" do
    get ponds_join_url
    assert_response :success
  end

  test "should get leave" do
    get ponds_leave_url
    assert_response :success
  end
end
