defmodule Mix.Tasks.Inbound.LeadAging do
  @shortdoc "Bucket untouched inbound leads by age"
  @moduledoc """
  mix inbound.lead_aging leads.csv [--now 2026-11-28T12:00:00Z]

  CSV columns: lead, created_at, first_touch_at (blank = untouched). More: https://www.onegtmlab.dev/glossary/inbound-lead
  """
  use Mix.Task

  @impl true
  def run(args) do
    {opts, files, _} = OptionParser.parse(args, strict: [now: :string])

    case files do
      [file] ->
        now = if opts[:now], do: elem(DateTime.from_iso8601(opts[:now]), 1), else: DateTime.utc_now()
        file |> File.read!() |> InboundLeadAging.parse_csv() |> InboundLeadAging.age(now) |> InboundLeadAging.render() |> Mix.shell().info()

      _ ->
        Mix.raise("usage: mix inbound.lead_aging leads.csv [--now RFC3339]")
    end
  end
end
