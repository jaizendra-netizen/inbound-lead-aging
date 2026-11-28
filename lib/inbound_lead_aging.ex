defmodule InboundLeadAging do
  @moduledoc """
  Age buckets for untouched inbound leads (see https://www.onegtmlab.dev/glossary/inbound-lead).

  Rows are maps with "lead", "created_at" (RFC 3339) and an optional "first_touch_at". Only leads with
  no first touch are aged, measured to `now`.
  """

  @buckets [{"under 1 hour", 60}, {"1 to 4 hours", 240}, {"4 to 24 hours", 1440}, {"1 to 3 days", 4320}, {"over 3 days", :infinity}]

  @doc "Bucket labels, freshest first."
  def buckets, do: Enum.map(@buckets, &elem(&1, 0))

  @doc "Bucket label for an age in minutes."
  def bucket(minutes) when is_number(minutes) and minutes >= 0 do
    @buckets |> Enum.find(fn {_, max} -> max == :infinity or minutes < max end) |> elem(0)
  end

  @doc """
  Returns `%{counts: %{bucket => n}, oldest: [{lead, minutes}], touched: n}`.
  `now` is a DateTime.
  """
  def age(rows, %DateTime{} = now) do
    {open, touched} = Enum.split_with(rows, &blank?(&1["first_touch_at"]))

    aged =
      Enum.map(open, fn r ->
        {:ok, created, _} = DateTime.from_iso8601(String.trim(r["created_at"]))
        {r["lead"], max(DateTime.diff(now, created, :second) / 60, 0)}
      end)

    counts = Map.new(buckets(), &{&1, 0})
    counts = Enum.reduce(aged, counts, fn {_, m}, acc -> Map.update!(acc, bucket(m), &(&1 + 1)) end)
    %{counts: counts, oldest: aged |> Enum.sort_by(&elem(&1, 1), :desc) |> Enum.take(5) |> Enum.map(fn {l, m} -> {l, round(m)} end), touched: length(touched)}
  end

  defp blank?(nil), do: true
  defp blank?(s), do: String.trim(to_string(s)) == ""

  @doc "Parse a simple CSV (header row, no quoted commas) into maps."
  def parse_csv(text) do
    case text |> String.split(~r/\r?\n/, trim: true) |> Enum.map(&String.split(&1, ",")) do
      [] -> []
      [head | rows] -> Enum.map(rows, fn r -> head |> Enum.map(&String.trim/1) |> Enum.zip(r ++ List.duplicate("", max(length(head) - length(r), 0))) |> Map.new() end)
    end
  end

  @doc "Render the result as plain text."
  def render(%{counts: counts, oldest: oldest, touched: touched}) do
    lines = Enum.map(buckets(), fn b -> "#{String.pad_trailing(b, 14)} #{counts[b]}" end)
    old = if oldest == [], do: [], else: ["oldest untouched: " <> Enum.map_join(oldest, ", ", fn {l, m} -> "#{l} (#{div(m, 60)}h #{rem(m, 60)}m)" end)]
    Enum.join(lines ++ old ++ ["already touched: #{touched}"], "\n") <> "\n"
  end
end
