# frozen_string_literal: true

appraise "rails-7.2" do
  gem "rails", "~> 7.2.0"
end

appraise "rails-8.0" do
  gem "rails", "~> 8.0.0"
end

appraise "rails-8.1" do
  gem "rails", "~> 8.1.0"
end

# Proves the `mcp ~> 1.4` floor in the gemspec; the other appraisals resolve the latest mcp.
appraise "rails-8.1-mcp-1.4" do
  gem "rails", "~> 8.1.0"
  gem "mcp", "1.4.0"
end
