# frozen_string_literal: true

module TalkToYourApp
  module Plugins
    module Flipper
      # Output-schema fragment for Flipper.gate_values, shared by the tools that
      # return a flag's gates.
      GATES_SCHEMA = {
        type: "object",
        properties: {
          boolean: { type: %w[boolean null] },
          actors: { type: "array", items: { type: "string" } },
          groups: { type: "array", items: { type: "string" } },
          percentage_of_actors: { type: %w[number null] },
          percentage_of_time: { type: %w[number null] },
        },
        required: %w[boolean actors groups percentage_of_actors percentage_of_time],
      }.freeze
    end
  end
end
