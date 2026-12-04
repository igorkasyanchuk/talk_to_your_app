# frozen_string_literal: true

require_relative "../../../tool"

module TalkToYourApp
  module Plugins
    module Jobs
      module Tools
        # Base for the job-metric tools. Each adapter plugin (:sidekiq,
        # :solid_queue) builds concrete subclasses bound to its adapter via
        # `adapter_name`, with an adapter-namespaced MCP name (e.g.
        # "sidekiq.queue_sizes"). Subclasses inherit the arguments/description
        # DSL from their template (see Tool.inherited).
        class Base < TalkToYourApp::Tool
          # A job as returned by Jobs::Interface#recent_jobs / #failed_jobs.
          JOB_SCHEMA = {
            type: "object",
            properties: {
              jid: { type: %w[string integer null] }, # Solid Queue falls back to its integer id
              class: { type: %w[string null] },
              queue: { type: %w[string null] },
              args: {},
              enqueued_at: { type: %w[string null] },
              error_message: { type: %w[string null] },
            },
            required: %w[jid class queue args enqueued_at error_message],
          }.freeze

          annotations read_only_hint: true, destructive_hint: false, idempotent_hint: true, open_world_hint: false

          class << self
            attr_accessor :adapter_name
          end

          private

          def adapter
            TalkToYourApp::Plugins::Jobs.adapter_for(self.class.adapter_name)
          end
        end
      end
    end
  end
end
