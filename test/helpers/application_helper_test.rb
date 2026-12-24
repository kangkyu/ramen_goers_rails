require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "external_link renders only http links" do
    assert_match 'href="https://example.com/a"', external_link("Website", "https://example.com/a")
    [ nil, "", "javascript:alert(1)", " javascript:alert(1)//http://x", "data:text/html,x" ].each do |url|
      assert_nil external_link("Website", url), url.inspect
    end
  end
end
