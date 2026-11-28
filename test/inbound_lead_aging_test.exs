defmodule InboundLeadAgingTest do
  use ExUnit.Case

  @now ~U[2026-11-28 12:00:00Z]
  @csv "lead,created_at,first_touch_at\na,2026-11-28T11:30:00Z,\nb,2026-11-28T09:00:00Z,\nc,2026-11-28T01:00:00Z,\nd,2026-11-26T12:00:00Z,\ne,2026-11-20T12:00:00Z,\nf,2026-11-28T10:00:00Z,2026-11-28T10:05:00Z\n"

  test "bucket edges" do
    assert InboundLeadAging.bucket(0) == "under 1 hour"
    assert InboundLeadAging.bucket(59.9) == "under 1 hour"
    assert InboundLeadAging.bucket(60) == "1 to 4 hours"
    assert InboundLeadAging.bucket(1440) == "1 to 3 days"
    assert InboundLeadAging.bucket(99_999) == "over 3 days"
  end

  test "counts untouched leads by bucket and skips touched" do
    r = InboundLeadAging.parse_csv(@csv) |> InboundLeadAging.age(@now)
    assert r.touched == 1
    assert r.counts["under 1 hour"] == 1
    assert r.counts["1 to 4 hours"] == 1
    assert r.counts["4 to 24 hours"] == 1
    assert r.counts["1 to 3 days"] == 1
    assert r.counts["over 3 days"] == 1
  end

  test "oldest first" do
    r = InboundLeadAging.parse_csv(@csv) |> InboundLeadAging.age(@now)
    assert hd(r.oldest) |> elem(0) == "e"
  end

  test "future created_at is age zero" do
    r = InboundLeadAging.age([%{"lead" => "x", "created_at" => "2026-11-28T13:00:00Z"}], @now)
    assert r.counts["under 1 hour"] == 1
  end

  test "render" do
    out = InboundLeadAging.parse_csv(@csv) |> InboundLeadAging.age(@now) |> InboundLeadAging.render()
    assert out =~ "under 1 hour   1"
    assert out =~ "already touched: 1"
    assert out =~ "e (192h 0m)"
  end
end
