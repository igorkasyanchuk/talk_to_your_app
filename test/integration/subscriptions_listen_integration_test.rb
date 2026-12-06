# frozen_string_literal: true

require "test_helper"
require "rack/mock"
require "json"

# The gem sends no notifications, so `subscriptions/listen` (MCP 2026-07-28)
# is refused rather than held open as an idle SSE stream.
class SubscriptionsListenIntegrationTest < TalkToYourApp::TestCase
  PROTOCOL_VERSION = "2026-07-28"

  def test_listen_is_refused
    TalkToYourApp.configure { |c| c.api_keys = { "claude-desktop" => "sk-good" } }

    response = Rack::MockRequest.new(TalkToYourApp.rack_app).post(
      "/mcp",
      input: JSON.dump(jsonrpc: "2.0", id: 1, method: "subscriptions/listen", params: {
        notifications: {},
        _meta: {
          "io.modelcontextprotocol/protocolVersion": PROTOCOL_VERSION,
          "io.modelcontextprotocol/clientInfo": { name: "test", version: "1" },
          "io.modelcontextprotocol/clientCapabilities": {},
        },
      }),
      "CONTENT_TYPE" => "application/json",
      "HTTP_ACCEPT" => "application/json, text/event-stream",
      "HTTP_AUTHORIZATION" => "Bearer sk-good",
      "HTTP_MCP_PROTOCOL_VERSION" => PROTOCOL_VERSION,
      "HTTP_MCP_METHOD" => "subscriptions/listen",
    )

    assert_equal 404, response.status
    assert_equal(-32_601, JSON.parse(response.body).dig("error", "code"))
  end
end
