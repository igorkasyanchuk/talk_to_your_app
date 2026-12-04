# frozen_string_literal: true

require_relative "../../../tool"

module TalkToYourApp
  module Plugins
    module Health
      module Tools
        class ListChecks < TalkToYourApp::Tool
          name        "health.list"
          description "List the names of registered health checks."
          annotations read_only_hint: true, destructive_hint: false, idempotent_hint: true, open_world_hint: false
          output_schema properties: { checks: { type: "array", items: { type: "string" } } }, required: %w[checks]

          def call(_args, _ctx)
            json(checks: TalkToYourApp.configuration.health_checks.keys.map(&:to_s).sort)
          end
        end
      end
    end
  end
end
