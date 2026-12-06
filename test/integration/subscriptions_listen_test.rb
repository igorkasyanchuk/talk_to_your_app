# frozen_string_literal: true

require "test_helper"
require "rack/mock"
require "json"

# MCP 2026-07-28 clients open a long-lived `subscriptions/listen` stream when
# the server serves it. This gem never sends notifications, so the stream is
# off by default and the server advertises only the tools capability.
class SubscriptionsListenTest < TalkToYourApp::TestCase
  MODERN_VERSION = "2026-07-28"

  class PingTool < TalkToYourApp::Tool
    name "ping.say"
    def call(_args, _ctx) = json(status: "pass")
  end

  class PingPlugin < TalkToYourApp::Plugin
    tools PingTool
  end

  def test_listen_is_refused_by_default
    configure_gem

    response = modern_post("subscriptions/listen", { notifications: {} })

    assert_equal 404, response.status
    assert_equal(-32_601, JSON.parse(response.body).dig("error", "code"))
  end

  def test_listen_opens_a_stream_when_enabled
    configure_gem(serve_subscriptions_listen: true)

    response = modern_post("subscriptions/listen", { notifications: {} })

    assert_equal 200, response.status
    assert_includes response.headers["Content-Type"], "text/event-stream"
  end

  def test_discover_advertises_only_tools
    configure_gem

    response = modern_post("server/discover")

    assert_equal 200, response.status, response.body
    assert_equal({ "tools" => {} }, JSON.parse(response.body).dig("result", "capabilities"))
  end

  def test_initialize_advertises_only_tools
    configure_gem
    driver_response = Rack::MockRequest.new(TalkToYourApp.rack_app).post(
      "/mcp",
      input: JSON.dump(jsonrpc: "2.0", id: 1, method: "initialize", params: {
        protocolVersion: "2025-11-25", capabilities: {}, clientInfo: { name: "test", version: "1" }
      }),
      "CONTENT_TYPE" => "application/json",
      "HTTP_ACCEPT" => "application/json",
      "HTTP_AUTHORIZATION" => "Bearer sk-good",
    )

    assert_equal({ "tools" => {} }, JSON.parse(driver_response.body).dig("result", "capabilities"))
  end

  private

  def configure_gem(**options)
    TalkToYourApp.register_plugin(:ping, PingPlugin)
    TalkToYourApp.configure do |c|
      c.api_keys = { "claude-desktop" => "sk-good" }
      c.plugin :ping, connection: false
      options.each { |key, value| c.public_send(:"#{key}=", value) }
    end
  end

  # A sessionless 2026-07-28 request: version header, method header, and the
  # per-request `_meta` envelope.
  def modern_post(method, params = {})
    params = params.merge(_meta: {
      "io.modelcontextprotocol/protocolVersion": MODERN_VERSION,
      "io.modelcontextprotocol/clientInfo": { name: "test", version: "1" },
      "io.modelcontextprotocol/clientCapabilities": {},
    })
    Rack::MockRequest.new(TalkToYourApp.rack_app).post(
      "/mcp",
      input: JSON.dump(jsonrpc: "2.0", id: 1, method: method, params: params),
      "CONTENT_TYPE" => "application/json",
      "HTTP_ACCEPT" => "application/json, text/event-stream",
      "HTTP_AUTHORIZATION" => "Bearer sk-good",
      "HTTP_MCP_PROTOCOL_VERSION" => MODERN_VERSION,
      "HTTP_MCP_METHOD" => method,
    )
  end
end
