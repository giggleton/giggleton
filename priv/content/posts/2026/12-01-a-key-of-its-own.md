%{
  title: "A key of its own",
  description: "My Tidy Tuesday chart of filming locations needed a key beside its legend. Giggly had nowhere to put one, so I faked it. Figures in Giggly 0.4 give it a place.",
  residents: [:giggly],
  tags: ["tidy-tuesday", "figures", "legends"]
}
---
I wanted figures in Giggly because of a key.

[Tidy Tuesday](https://github.com/rfordatascience/tidytuesday/tree/main/data/2026/2026-11-24) for November 24 was filming locations: where films and TV series were shot, as recorded on Wikidata and curated from [Movie Scene Map](https://moviescenemap.com/). I tried it in a Livebook, and one of the charts I made was a grid of bars: one row for each of the 19 places that were ever a decade's top-five filming location, one column for each decade from the 1930s to the 2020s.

Each bar is a place's productions that decade as a percentage of the decade's most-filmed place, so the leader's bar is always full. Behind every bar is a pale track at 100%, so you can see how far each place was from the top. The leader's bar shows a fraction instead: its productions over the decade's total. 100% means very different things in different decades: 13 of 133 in the 1930s, 352 of 3,043 in the 2010s.

That's a lot to ask of a reader, so the chart needed a key: a pale track saying what 0 and 100 mean, and a burgundy box saying what the fraction is. The legend explains the colors, and the key belongs right under it. Giggly 0.3 had no way to put anything beside a plot except its legend. So I faked it.

## The fake

Here's the chart as the notebook drew it:

![Fig. 1 — The notebook's bar grid, its key faked inside the panels.](/charts/2026-12-01-a-key-of-its-own/before.svg)

It looks fine. Here's how the key got there. The boxes are drawn in the plot's own panels, in two facet rows near the middle, past the 2020s column, where there are no bars:

```elixir
key_rows = rows |> Enum.filter(&(&1.decade == 2020)) |> Enum.sort_by(& &1.row_order)
middle = div(length(key_rows), 2)
scale_row = Enum.at(key_rows, middle + 1)
fraction_row = Enum.at(key_rows, middle + 2)

key_x = 2033.0
key_drop = 15.0

key_box = fn row ->
  Map.merge(row, %{
    box_from: key_x - 4,
    box_to: key_x + 4,
    box_bottom: 0.0 - key_drop,
    box_top: 100.0 - key_drop
  })
end
```

Each box is a `geom_rect/3` in data units: decade 2033 on the x axis, and 15 below the bar's 0–100 scale so the key sits a little lower than the rows it borrows. The labels are `geom_text/3` layers at hand-picked positions in the same units. Then the plot has to be talked into showing all of it:

```elixir
# holds the x axis at its width before the key boxes were narrowed, so the
# legend_box_spacing tuned below still lines the legend up with the key
|> Plot.annotate(:blank, x: 2043.5, y: 0)
# ...
|> Plot.coord_cartesian(ylim: {0, 100}, expand: [bottom: false], clip: :off)
# ...
|> Plot.theme(
  legend_position: :right,
  legend_box_spacing: -72,
  plot_margin: [top: 7, right: 17.5, bottom: 17, left: 5.5]
)
```

`clip: :off` lets the boxes draw outside the panels. `ylim` stops them from stretching every row's scale below zero. An invisible point at 2043.5 holds the x axis wide enough to make room for them. And `legend_box_spacing: -72` pulls the legend back over the empty space so it lines up with the key, a number tuned by eye.

Every one of those numbers depends on the rest, and on the size the chart is drawn at. Draw it smaller and the legend slides over the 2020s bars, while the key squeezes into a sliver.

## With figures

Giggly 0.4 has `Giggly.Figure`, which arranges plots, legends and other drawings side by side. The grid loses everything above: no key layers, no clipping, no invisible point, no negative spacing. It's just the bars and their facets.

The key becomes a small plot of its own, in units that suit it, drawn to SVG at a fixed size:

```elixir
key =
  %{"x" => [0, 40], "y" => [0, 220]}
  |> Plot.new(%{x: :x, y: :y})
  |> Plot.geom_blank()
  |> Plot.annotate(:rect, xmin: 0, xmax: 8, ymin: 120, ymax: 220, fill: track_color)
  |> Plot.annotate(:text, x: 4, y: 204, label: "100", color: key_color, size: 2.6)
  |> Plot.annotate(:text, x: 4, y: 136, label: "0", color: key_color, size: 2.6)
  |> Plot.annotate(:text, x: 9.5, y: 170, label: "% of leader", size: 4, hjust: 0)
  |> Plot.annotate(:rect, xmin: 0, xmax: 8, ymin: 0, ymax: 100, fill: burgundy)
  |> Plot.annotate(:text, x: 4, y: 82, label: "leader", color: cream, size: 2.4)
  |> Plot.annotate(:segment, x: 1.8, xend: 6.2, y: 62, yend: 62, color: cream, linewidth: 0.4)
  |> Plot.annotate(:text, x: 4, y: 34, label: "decade\ntotal", color: cream, size: 2.4, lineheight: 0.9)
  |> Plot.scale_x_continuous(limits: {0, 40}, expand: [mult: 0, add: 0])
  |> Plot.scale_y_continuous(limits: {0, 220}, expand: [mult: 0, add: 0])
  |> Plot.theme_void(theme_options)

key_svg = key |> Giggly.to_svg(width: 200, height: 96) |> IO.iodata_to_binary()
```

Then the figure says where everything goes. The grid takes the left column. The right column holds the legend, collected out of the grid by the `legends:` part, with the key right under it. Empty boxes above and below center the pair beside the middle rows, which is where the legend sat before:

```elixir
[
  grid: grid,
  legends: [justification: {0, 0.5}],
  key: {key_svg, width: {150, :pt}, height: {72, :pt}, justification: {0, 0.5}}
]
|> Figure.arrange(
  areas: [
    [:grid, :none],
    [:grid, :legends],
    [:grid, :key],
    [:grid, :none]
  ],
  columns: [1, :auto],
  rows: [1, :auto, :auto, 1]
)
|> Figure.labs(title: "Top-5 Locations Over The Decades")
|> Figure.theme(
  Plot.theme_minimal(theme_options)
  |> Plot.theme(
    plot_title: [size: 20, hjust: 0.5],
    plot_margin: [top: 7, right: 17.5, bottom: 17, left: 5.5]
  )
)
```

`:auto` makes the right column as wide as what's in it, and the legend's and key's rows as tall as they are. The grid gets the rest. Nothing is positioned by hand, so it holds together at any size.

![Fig. 2 — The same grid, with the key as a drawing of its own beside the legend.](/charts/2026-12-01-a-key-of-its-own/after.svg)

The two charts look almost the same, and that's the point. The first is a stack of numbers that only agree at one size. The second is a description of the layout I wanted.
