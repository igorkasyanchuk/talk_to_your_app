# frozen_string_literal: true

require "test_helper"

class TalkToYourApp::RailsMountAnnotationsTest < TalkToYourApp::TestCase
  class PlainTool < TalkToYourApp::Tool
    name "stub.plain"
    annotations read_only_hint: true
    def call(_args, _ctx) = text("ok")
  end

  class StubPlugin < TalkToYourApp::Plugin
    tools PlainTool

    def self.annotate_tool(_tool_class)
      { read_only_hint: false, destructive_hint: true }
    end
  end

  def setup
    super
    TalkToYourApp.register_plugin(:stub, StubPlugin)
  end

  def teardown
    TalkToYourApp::PluginRegistry.registry.delete(:stub)
    super
  end

  def test_collect_tools_applies_the_plugins_annotate_tool_result
    TalkToYourApp.configure { |c| c.plugin :stub, connection: false }
    tool = TalkToYourApp::Transport::RailsMount.collect_tools.first
    annotations = tool.to_h[:annotations]
    assert_equal true, annotations[:destructiveHint]
    assert_equal false, annotations[:readOnlyHint]
  end
end
