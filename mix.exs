defmodule InboundLeadAging.MixProject do
  use Mix.Project

  def project do
    [
      app: :inbound_lead_aging,
      version: "1.0.0",
      elixir: "~> 1.14",
      start_permanent: false,
      deps: [{:ex_doc, "~> 0.34", only: :dev, runtime: false}],
      docs: [main: "readme", extras: ["README.md"], source_url: "https://github.com/jaizendra-netizen/inbound-lead-aging", homepage_url: "https://www.onegtmlab.dev/glossary/inbound-lead"],
      description: "Elixir library and Mix task that buckets untouched inbound leads by age (under 1 hour, 1 to 4 hours, 4 to 24 hours, 1 to 3 days, over 3 days) so the oldest get worked first.",
      package: [
        licenses: ["MIT"],
        files: ~w(lib test mix.exs README.md LICENSE),
        links: %{
          "GitHub" => "https://github.com/jaizendra-netizen/inbound-lead-aging",
          "Website" => "https://www.onegtmlab.dev/glossary/inbound-lead"
        }
      ]
    ]
  end

  def application, do: [extra_applications: [:logger]]
end
