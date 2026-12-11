# frozen_string_literal: true

require "test_helper"
require "active_record/fixtures"
require "support/mcp_driver"
require "support/flipper_test_setup"

# Create the Flipper tables outside the fixture transaction: SQLite DDL is
# transactional, so tables created inside it vanish at rollback.
TalkToYourApp::FlipperTestSetup.install!

# A host app's request specs run inside Rails' transactional fixtures. When a
# connection is established mid-test, Rails shares every pool's :writing pool
# config with its other roles. A :reading-only pool class left no :writing pool
# to share, so the next tool that built a pool failed with "The `pool_config`
# for the :reading role and :default shard was `nil`".
class TransactionalFixturesIntegrationTest < ActiveSupport::TestCase
  include ActiveRecord::TestFixtures

  self.use_transactional_tests = true

  def setup
    TalkToYourApp.reset_configuration!
    TalkToYourApp::FlipperTestSetup.reset!
    TalkToYourApp.configure do |c|
      c.api_keys = { "claude-desktop" => "sk-good" }
      c.connection :reader, database: "primary"
      c.connection :writer, database: "primary", role: :writing
      c.plugin :db, connection: :reader
      c.plugin :flipper, connection: :writer
    end
    @driver = TalkToYourApp::McpDriver.new(TalkToYourApp.rack_app, auth: "Bearer sk-good")
    @driver.initialize_session
  end

  def teardown
    TalkToYourApp.reset_configuration!
  end

  def test_flipper_call_after_db_call
    db = @driver.call_tool_result("db.query", { sql: "SELECT 1 AS one" })
    refute db.dig("result", "isError"), db.dig("result", "content", 0, "text")

    flags = @driver.call_tool_result("flipper.list_flags")
    refute flags.dig("result", "isError"), flags.dig("result", "content", 0, "text")
  end
end
