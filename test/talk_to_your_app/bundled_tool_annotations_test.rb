# frozen_string_literal: true

require "test_helper"

class TalkToYourApp::BundledToolAnnotationsTest < TalkToYourApp::TestCase
  Plugins = TalkToYourApp::Plugins

  READ = { readOnlyHint: true, destructiveHint: false, idempotentHint: true, openWorldHint: false }.freeze
  READ_OPEN = READ.merge(openWorldHint: true).freeze
  WRITE = { readOnlyHint: false, destructiveHint: true, idempotentHint: true, openWorldHint: false }.freeze

  def bundled_tools
    {
      Plugins::Db::Tools::Query => READ,
      Plugins::Db::Tools::Tables => READ,
      Plugins::Db::Tools::Schema => READ,
      Plugins::Flipper::Tools::ListFlags => READ,
      Plugins::Flipper::Tools::ReadFlag => READ,
      Plugins::Flipper::Tools::EnabledFlags => READ,
      Plugins::Flipper::Tools::EnableFlag => WRITE,
      Plugins::Flipper::Tools::DisableFlag => WRITE,
      Plugins::Health::Tools::ListChecks => READ,
      Plugins::Health::Tools::RunCheck => READ_OPEN,
      Plugins::Cache::ClearTool => WRITE,
      Plugins::Rake::Tools::Run => WRITE.merge(idempotentHint: false, openWorldHint: true),
    }
  end

  def test_every_bundled_tool_declares_the_expected_annotations_and_an_output_schema
    bundled_tools.each do |tool_class, expected|
      mcp_tool = tool_class.to_mcp_tool
      assert_equal expected, mcp_tool.to_h[:annotations], "#{tool_class} annotations"
      refute_nil mcp_tool.output_schema, "#{tool_class} output_schema"
    end
  end

  def test_built_jobs_tools_inherit_the_annotations
    %i[sidekiq solid_queue].each do |adapter|
      Plugins::Jobs.build_tools(adapter).each do |tool_class|
        assert_equal READ, tool_class.to_mcp_tool.to_h[:annotations], tool_class.tool_name
        refute_nil tool_class.output_schema, tool_class.tool_name
      end
    end
  end
end
