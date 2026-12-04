# frozen_string_literal: true

ENV["RAILS_ENV"] = "test"

require_relative "dummy/config/environment"

require "active_record"
ActiveRecord::Migration.verbose = false
load File.expand_path("dummy/db/schema.rb", __dir__)

require "minitest/autorun"

module TalkToYourApp
  # Base class for gem unit tests. Resets the configuration singleton around
  # each test so configuration set in one test never leaks into the next.
  class TestCase < Minitest::Test
    def setup
      TalkToYourApp.reset_configuration!
      super
    end

    def teardown
      super
      TalkToYourApp.reset_configuration!
    end

    # Asserts a non-error tool response carries structuredContent that conforms
    # to the tool's declared output schema, as it would on the wire (JSON
    # round-tripped, so symbols and Times become strings).
    def assert_conforms_to_output_schema(tool_class, response)
      refute response.error?, "expected a successful response, got: #{response.content.inspect}"
      refute_nil response.structured_content, "#{tool_class.tool_name} returned no structuredContent"
      wire = JSON.parse(JSON.generate(response.structured_content))
      tool_class.to_mcp_tool.output_schema.validate_result(wire)
    end
  end
end
