require "test_helper"

class RipplesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get ripples_index_url
    assert_response :success
  end

  test "should get show" do
    get ripples_show_url
    assert_response :success
  end

  test "should get new" do
    get ripples_new_url
    assert_response :success
  end

  test "should get create" do
    get ripples_create_url
    assert_response :success
  end

  test "should get edit" do
    get ripples_edit_url
    assert_response :success
  end

  test "should get update" do
    get ripples_update_url
    assert_response :success
  end

  test "should get destroy" do
    get ripples_destroy_url
    assert_response :success
  end
end
