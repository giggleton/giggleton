%{
  title: "Beautiful Plotting in Giggly",
  description: "A tour of Giggly through the examples of Cédric Scherer's ggplot2 tutorial: axes, titles, legends, themes, facets, colors and chart types, all on one year-round dataset.",
  residents: [:giggly, :pica],
  tags: ["tutorial"]
}
---
If you've learned ggplot2, chances are you've landed on Cédric Scherer's [A ggplot2 Tutorial for Beautiful Plotting in R](https://www.cedricscherer.com/2019/08/05/a-ggplot2-tutorial-for-beautiful-plotting-in-r/) at some point.

This post takes his many, many examples and draws them in Giggly.

> This post is an adaptation of [A ggplot2 Tutorial for Beautiful Plotting in R](https://www.cedricscherer.com/2019/08/05/a-ggplot2-tutorial-for-beautiful-plotting-in-r/) by Cédric Scherer, used under the [Creative Commons Attribution 4.0 International license](https://creativecommons.org/licenses/by/4.0/). The plots are redrawn in Giggly, the code is translated to Elixir, the text is my own, and some examples are changed or left out.

## The data

The data is daily weather and air quality for Chicago from 1997 through 2000, a subset of the National Morbidity and Mortality Air Pollution Study (NMMAPS) from Roger Peng's book *Statistical Methods in Environmental Epidemiology with R*. It has 1,461 rows: a date, the temperature in °F, ozone, dewpoint, PM10 particles, the season and the year. I read his CSV into a map of columns, with `season` as a `Giggly.Factor`, so the seasons come in calendar order rather than alphabetically:

```elixir
chic = %{
  "date" => [~D[1997-01-01], ~D[1997-01-02], ...],
  "temp" => [36.0, 45.0, ...],
  "season" => Giggly.Factor.new(["Winter", "Winter", ...],
    levels: ["Winter", "Spring", "Summer", "Autumn"]),
  ...
}
```

## A default plot

```elixir
alias Giggly.Plot

chic
|> Plot.new(%{x: :date, y: :temp})
|> Plot.geom_point()
```

![Fig. 1 — Daily temperatures in Chicago, 1997 to 2000, with Giggly's default look.](/charts/2026-11-30-beautiful-plotting-in-giggly/default.svg)

Layers stack on one another. Here are points as firebrick diamonds, with a dotted line through them:

```elixir
chic
|> Plot.new(%{x: :date, y: :temp})
|> Plot.geom_point(color: "firebrick", shape: :diamond, size: 2)
|> Plot.geom_line(color: "firebrick", linetype: :dotted, linewidth: 0.3)
```

![Fig. 2 — The same plot as firebrick diamonds joined by a dotted line.](/charts/2026-11-30-beautiful-plotting-in-giggly/styled.svg)

From here on, every plot adds `|> Plot.theme_bw()`, which I leave out of the code below to keep it short.

## Working with axes

`labs/2` names the axes, and `theme/2` styles their titles. Each part of the plot is a theme element with a name, such as `axis_title_x`, set to a keyword list of its properties. A margin gives a title room from its axis:

```elixir
chic
|> Plot.new(%{x: :date, y: :temp})
|> Plot.geom_point(color: "firebrick")
|> Plot.labs(x: "Year", y: "Temperature (°F)")
|> Plot.theme(
  axis_title_x: [margin: [top: 10], size: 15],
  axis_title_y: [margin: [right: 10], size: 15]
)
```

![Fig. 3 — Bigger axis titles, set apart from the axes.](/charts/2026-11-30-beautiful-plotting-in-giggly/axis-titles.svg)

Elements inherit. Setting `axis_title` styles both titles, and `axis_title_y` then changes only the y one:

```elixir
|> Plot.theme(
  axis_title: [color: "sienna", size: 15, face: :bold],
  axis_title_y: [color: "orangered", face: :bold_italic]
)
```

![Fig. 4 — Both titles bold and sienna, the y title orange-red and italic too.](/charts/2026-11-30-beautiful-plotting-in-giggly/axis-title-style.svg)

Tick labels are `axis_text`. Turn them with `angle`, and `hjust` and `vjust` line their ends up with the ticks:

```elixir
|> Plot.theme(axis_text_x: [angle: 50, vjust: 1, hjust: 1, size: 12])
```

![Fig. 5 — The year labels turned 50 degrees.](/charts/2026-11-30-beautiful-plotting-in-giggly/axis-text.svg)

`ylim/3` sets the scale's limits, so every day above 50°F is dropped from the plot entirely, not just hidden. `coord_cartesian(ylim: ...)` zooms in instead and keeps them.

```elixir
|> Plot.ylim(0, 50)
```

![Fig. 6 — With ylim, the days above 50°F are gone.](/charts/2026-11-30-beautiful-plotting-in-giggly/ylim.svg)

To make a plot start at the origin, give the scales limits that start at zero and leave the other end open. Turning off the expansion and the clipping lets the axes meet at zero, and points at the edges are drawn whole. `chic_high` is the days above 25°F with ozone above 20 ppb:

```elixir
chic_high
|> Plot.new(%{x: :temp, y: :o3})
|> Plot.geom_point(color: "darkcyan")
|> Plot.labs(x: "Temperature higher than 25°F", y: "Ozone higher than 20 ppb")
|> Plot.scale_x_continuous(limits: {0, nil}, expand: [mult: 0, add: 0])
|> Plot.scale_y_continuous(limits: {0, nil}, expand: [mult: 0, add: 0])
|> Plot.coord_cartesian(clip: :off)
```

![Fig. 7 — Hot, high-ozone days, the axes starting at zero.](/charts/2026-11-30-beautiful-plotting-in-giggly/origin.svg)

`coord_fixed/2` fixes how long a unit is on one axis compared with the other. Here, a unit of y is a fifth as long as a unit of x. The noise is `:rand.normal/0` from a fixed seed, so the chart comes out the same every time it's drawn. At this ratio the plot is too short for the y title on one line, so `\n` breaks it in two:

```elixir
noisy
|> Plot.new(%{x: :temp, y: :noisy})
|> Plot.geom_point(color: "sienna")
|> Plot.labs(x: "Temperature (°F)", y: "Temperature (°F)\n+ random noise")
|> Plot.lims(x: {0, 100}, y: {0, 150})
|> Plot.coord_fixed(ratio: 1 / 5)
```

`noisy` is `chic` with a `noisy` column, each day's temperature plus noise with a standard deviation of 20.

![Fig. 8 — Temperature against temperature plus noise, at a fixed ratio.](/charts/2026-11-30-beautiful-plotting-in-giggly/fixed.svg)

A scale's `labels:` can take a function. It's handed the breaks and returns a label for each:

```elixir
|> Plot.scale_y_continuous(
  labels: fn breaks -> Enum.map(breaks, &"#{round(&1)} Degrees Fahrenheit") end
)
```

![Fig. 9 — Tick labels written out by a function.](/charts/2026-11-30-beautiful-plotting-in-giggly/label-function.svg)

## Working with titles

`labs/2` takes a title, subtitle, caption and tag too:

```elixir
|> Plot.labs(
  x: "Year",
  y: "Temperature (°F)",
  title: "Temperatures in Chicago",
  subtitle: "Seasonal pattern of daily temperatures from 1997 to 2001",
  caption: "Data: NMMAPS",
  tag: "Fig. 1"
)
```

![Fig. 10 — A title, subtitle, caption and tag.](/charts/2026-11-30-beautiful-plotting-in-giggly/titles.svg)

By default, a title lines up with the panel. With a long title and long tick labels, lining it up with the whole plot looks better, and `plot_title_position: :plot` does that:

```elixir
|> Plot.theme(
  plot_title: [size: 12, face: :bold_italic],
  plot_caption: [hjust: 0],
  plot_title_position: :plot,
  plot_caption_position: :plot
)
```

![Fig. 11 — The title and caption lined up with the plot's left edge.](/charts/2026-11-30-beautiful-plotting-in-giggly/title-position.svg)

Fonts are [Pica](/residents/pica)'s job: register a font once, then name it in the theme:

```elixir
{:ok, font} = Pica.load(File.read!("Lobster-Regular.ttf"))
:ok = Pica.register("Lobster", plain: font)

# ...and the same for Source Serif 4

|> Plot.theme(
  plot_title: [family: "Lobster", hjust: 0.5, size: 25],
  plot_subtitle: [family: "Source Serif 4", hjust: 0.5, size: 15]
)
```

![Fig. 12 — A title in Lobster and a subtitle in Source Serif 4.](/charts/2026-11-30-beautiful-plotting-in-giggly/fonts.svg)

## Working with legends

Map color to the season and you get a legend. Here the seasons are plain strings, so they come in alphabetical order:

```elixir
chic
|> Plot.new(%{x: :date, y: :temp, color: :season})
|> Plot.geom_point()
|> Plot.labs(x: "Year", y: "Temperature (°F)")
```

![Fig. 13 — Temperatures colored by season, with the default legend.](/charts/2026-11-30-beautiful-plotting-in-giggly/legend.svg)

`legend_position: :none` removes the legend, and `labs(color: :none)` removes only its title. Putting the legend on top also lays its keys out in a row:

```elixir
|> Plot.labs(color: :none)
|> Plot.theme(legend_position: :top)
```

![Fig. 14 — The legend above the plot, without a title.](/charts/2026-11-30-beautiful-plotting-in-giggly/legend-top.svg)

`legend_position: :inside` puts the legend inside the panel, at the point `legend_position_inside` gives as shares of the panel's width and height:

```elixir
|> Plot.theme(
  legend_position: :inside,
  legend_position_inside: {0.5, 0.97},
  legend_direction: :horizontal,
  legend_background: [fill: "transparent"]
)
```

![Fig. 15 — A horizontal legend inside the top of the panel.](/charts/2026-11-30-beautiful-plotting-in-giggly/legend-inside.svg)

From here on, `season` is the factor, so the keys come in calendar order. A scale names the legend and relabels its keys, and `legend_title` styles the title:

```elixir
|> Plot.scale_color_discrete(
  name: "Seasons:",
  labels: ["Dec—Feb", "Mar—May", "Jun—Aug", "Sep—Nov"]
)
|> Plot.theme(
  legend_title: [family: "Source Serif 4", color: "chocolate", size: 14, face: :bold]
)
```

![Fig. 16 — Seasons in calendar order, labeled by month.](/charts/2026-11-30-beautiful-plotting-in-giggly/legend-labels.svg)

Points in a legend are drawn at the layer's size, which is often too small to read the color. `override_aes:` draws the keys bigger without changing the plot:

```elixir
|> Plot.guides(color: {:legend, override_aes: [size: 6]})
|> Plot.theme(legend_key: [fill: :none])
```

![Fig. 17 — Bigger legend keys on a clear background.](/charts/2026-11-30-beautiful-plotting-in-giggly/legend-keys.svg)

A legend can also list layers rather than values. Map each layer's color to a constant, give the constants colors with `scale_color_manual/2`, and override the keys so the line's key is a line and the points' key is a point:

```elixir
chic
|> Plot.new(%{x: :date, y: :o3})
|> Plot.geom_line(%{color: {:constant, "line"}})
|> Plot.geom_point(%{color: {:constant, "points"}})
|> Plot.labs(x: "Year", y: "Ozone")
|> Plot.scale_color_manual(name: :none, values: %{"points" => "#EE7600", "line" => "#BEBEBE"})
|> Plot.guides(color: {:legend, override_aes: [linetype: [1, 0], shape: [:none, 16]]})
```

![Fig. 18 — Ozone as a gray line and orange points, each in the legend.](/charts/2026-11-30-beautiful-plotting-in-giggly/legend-manual.svg)

A continuous color gets a color bar:

```elixir
chic
|> Plot.new(%{x: :date, y: :temp, color: :temp})
|> Plot.geom_point()
|> Plot.labs(x: "Year", y: "Temperature (°F)", color: "Temperature (°F)")
```

![Fig. 19 — Temperature colored by temperature, with a color bar.](/charts/2026-11-30-beautiful-plotting-in-giggly/legend-colorbar.svg)

`guides(color: :colorsteps)` cuts the bar into blocks at the breaks. `:legend` and `:bins` are the other choices.

```elixir
|> Plot.guides(color: :colorsteps)
```

![Fig. 20 — The same plot with color steps.](/charts/2026-11-30-beautiful-plotting-in-giggly/legend-colorsteps.svg)

## Working with backgrounds and grid lines

The panel's background and grid lines are theme elements like the rest:

```elixir
|> Plot.theme(
  panel_background: [fill: "#E5E5E5"],
  panel_grid_major: [color: "#1A1A1A", linewidth: 0.5],
  panel_grid_minor: [color: "#B3B3B3", linewidth: 0.25]
)
```

![Fig. 21 — A gray panel with dark major grid lines.](/charts/2026-11-30-beautiful-plotting-in-giggly/grid.svg)

A scale's breaks decide where the grid lines go:

```elixir
|> Plot.scale_y_continuous(
  breaks: Enum.to_list(0..100//10),
  minor_breaks: Enum.map(0..40, &(&1 * 2.5))
)
```

![Fig. 22 — A major grid line every 10°F, a minor one every 2.5°F.](/charts/2026-11-30-beautiful-plotting-in-giggly/breaks.svg)

The plot's background is a separate element from the panel's. With the panel's fill removed, the plot's gray shows through:

```elixir
|> Plot.theme(
  panel_background: [fill: :none],
  plot_background: [fill: "#999999", color: "#4D4D4D", linewidth: 2]
)
```

![Fig. 23 — A gray plot background, showing through the panel.](/charts/2026-11-30-beautiful-plotting-in-giggly/plot-background.svg)

## Working with margins

`plot_margin` takes a length for each side:

```elixir
|> Plot.theme(
  plot_background: [fill: "#999999"],
  plot_margin: [top: {0.5, :cm}, right: {1.5, :cm}, bottom: {0.5, :cm}, left: {4, :cm}]
)
```

![Fig. 24 — Wide margins, most of them on the left.](/charts/2026-11-30-beautiful-plotting-in-giggly/margins.svg)

## Working with multi-panel plots

`facet_wrap/3` draws a panel for each year. All the panels share one x axis, so each year's points crowd into a quarter of it:

```elixir
chic
|> Plot.new(%{x: :date, y: :temp})
|> Plot.geom_point(color: "#458B00", alpha: 0.3)
|> Plot.labs(x: "Year", y: "Temperature (°F)")
|> Plot.theme(axis_text_x: [angle: 45, vjust: 1, hjust: 1])
|> Plot.facet_wrap(:year, nrow: 1)
```

![Fig. 25 — One panel per year in a row, sharing an x axis.](/charts/2026-11-30-beautiful-plotting-in-giggly/facet-row.svg)

`scales: :free` gives each panel its own axes:

```elixir
|> Plot.facet_wrap(:year, nrow: 2, scales: :free)
```

![Fig. 26 — Four panels, each with its own axes.](/charts/2026-11-30-beautiful-plotting-in-giggly/facet-free.svg)

`facet_grid/2` crosses two variables, years down and seasons across:

```elixir
|> Plot.facet_grid(rows: :year, cols: :season)
```

![Fig. 27 — A grid of panels, a row per year and a column per season.](/charts/2026-11-30-beautiful-plotting-in-giggly/facet-grid.svg)

The strips are `strip_text` and `strip_background`:

```elixir
|> Plot.facet_wrap(:year, nrow: 1, scales: :free_x)
|> Plot.theme(
  strip_text: [face: :bold, color: "#458B00", hjust: 0, size: 20],
  strip_background: [fill: "#66CD00", linetype: :dotted]
)
```

![Fig. 28 — Big green strip labels on dotted green strips.](/charts/2026-11-30-beautiful-plotting-in-giggly/strips.svg)

Facets split one plot into panels. To put different plots together, `Giggly.Figure.arrange/2` takes a list of them. Here are two: temperatures colored by season, with a rug along the axes, and ozone as orange points on a gray line:

```elixir
alias Giggly.Figure

p1 =
  chic
  |> Plot.new(%{x: :date, y: :temp, color: :season})
  |> Plot.geom_point()
  |> Plot.geom_rug()
  |> Plot.labs(x: "Year", y: "Temperature (°F)")

p2 =
  chic
  |> Plot.new(%{x: :date, y: :o3})
  |> Plot.geom_line(color: "#BEBEBE")
  |> Plot.geom_point(color: "#EE7600")
  |> Plot.labs(x: "Year", y: "Ozone")

Figure.arrange([p1, p2])
```

![Fig. 29 — Temperatures and ozone side by side.](/charts/2026-11-30-beautiful-plotting-in-giggly/figure-row.svg)

The two panels get the same width, and the legend takes room of its own. `columns: 1` stacks the plots instead, and their panels line up down the column:

```elixir
Figure.arrange([p1, p2], columns: 1)
```

![Fig. 30 — Temperatures above ozone, their panels lined up.](/charts/2026-11-30-beautiful-plotting-in-giggly/figure-column.svg)

Naming the parts lets `areas:` place them, one list of names per row, a name repeated in neighboring boxes spanning them. `green` is the first plot of this section, before its facets:

```elixir
[green: green, p2: p2, p1: p1]
|> Figure.arrange(areas: [[:green, :p2], [:p1, :p1]])
```

![Fig. 31 — The green scatter and ozone side by side, temperatures by season across the whole width below.](/charts/2026-11-30-beautiful-plotting-in-giggly/figure-areas.svg)

## Working with colors

`color` is a shape's outline and `fill` its inside:

```elixir
chic
|> Plot.new(%{x: :year})
|> Plot.geom_bar(%{fill: :season}, color: "#BEBEBE", linewidth: 2)
|> Plot.labs(x: "Year", y: "Observations", fill: "Season:")
```

![Fig. 32 — Days per year, stacked by season, each bar outlined in gray.](/charts/2026-11-30-beautiful-plotting-in-giggly/bars.svg)

For a categorical variable, `scale_color_manual/2` takes colors of your own, one per value in order:

```elixir
|> Plot.scale_color_manual(values: ["#104E8B", "#6E8B3D", "#9A32CD", "#FFC125"])
```

![Fig. 33 — Seasons in blue, olive, purple and gold.](/charts/2026-11-30-beautiful-plotting-in-giggly/manual-colors.svg)

The ColorBrewer palettes are built in:

```elixir
|> Plot.scale_color_brewer(palette: "Set1")
```

![Fig. 34 — Seasons in ColorBrewer's Set1.](/charts/2026-11-30-beautiful-plotting-in-giggly/brewer.svg)

For a continuous variable, `scale_color_gradient2/2` runs from one color through a middle one to another. Here the middle is the mean temperature:

```elixir
mid = Enum.sum(chic["temp"]) / length(chic["temp"])

|> Plot.scale_color_gradient2(midpoint: mid, low: "#dd8a0b", mid: "#EBEBEB", high: "#32a676")
```

![Fig. 35 — Temperatures diverging from the mean, orange below and green above.](/charts/2026-11-30-beautiful-plotting-in-giggly/gradient2.svg)

Viridis has several palettes, and a figure shows four of them at once. `by_temp` is the plot from Fig. 19, temperatures colored by temperature:

```elixir
[viridis: "'viridis' (default)", inferno: "'inferno'", plasma: "'plasma'", cividis: "'cividis'"]
|> Enum.map(fn {option, title} ->
  by_temp
  |> Plot.scale_color_viridis_c(option: option)
  |> Plot.labs(title: title)
  |> Plot.theme(legend_position: :bottom, legend_title_position: :top)
end)
|> Figure.arrange(columns: 2)
```

![Fig. 36 — Viridis's viridis, inferno, plasma and cividis palettes.](/charts/2026-11-30-beautiful-plotting-in-giggly/viridis.svg)

A mapping can also change a color after the scale has picked it, with `{:after_scale, ...}`. Each box below is filled with a lighter, grayer version of its own outline color, using the color functions in the Scales library:

```elixir
alias Scales.ColorOperations

chic
|> Plot.new(%{x: :date, y: :temp})
|> Plot.geom_boxplot(
  %{
    color: :season,
    fill:
      {:after_scale,
       [{&ColorOperations.saturate/2, [{&ColorOperations.lighter/2, [:color, 30]}, -30]}]}
  },
  linewidth: 1
)
|> Plot.scale_color_brewer(palette: "Dark2", guide: :none)
```

![Fig. 37 — Boxes by season, each filled with a lighter version of its outline.](/charts/2026-11-30-beautiful-plotting-in-giggly/after-scale.svg)

## Working with themes

Giggly comes with complete themes: `theme_gray`, `theme_bw`, `theme_minimal`, `theme_classic` and more.

```elixir
chic
|> Plot.new(%{x: :temp, y: :o3})
|> Plot.theme_minimal()
|> Plot.geom_point()
|> Plot.labs(x: "Temperature (°F)", y: "Ozone", title: "Temperature and Ozone Levels in Chicago")
```

![Fig. 38 — Temperature against ozone in theme_minimal.](/charts/2026-11-30-beautiful-plotting-in-giggly/theme-minimal.svg)

A theme is also a value you can keep and reuse. Start from a complete theme and write down only what you change:

```elixir
custom =
  Plot.theme_gray(base_size: 12)
  |> Plot.theme(
    axis_text: [size: {:rel, 1.1}, color: "#4D4D4D"],
    axis_ticks: [color: "#4D4D4D", linewidth: 0.7],
    axis_ticks_length: 4,
    axis_title: [size: {:rel, 1.3}, face: :bold],
    panel_background: [fill: "white", color: :none],
    panel_border: [color: "#4D4D4D", fill: :none, linewidth: 0.7],
    panel_grid_major: [color: "#E5E5E5", linewidth: 1],
    panel_grid_minor: [color: "#E5E5E5", linewidth: 0.5, linetype: :dashed],
    plot_title: [size: {:rel, 1.8}, hjust: 0.5, face: :bold, margin: [bottom: 7.2]],
    plot_margin: 12
  )

chic
|> Plot.new(%{x: :date, y: :temp, color: :season})
|> Plot.geom_point()
|> Plot.labs(x: "Year", y: "Temperature (°F)", title: "Temperatures in Chicago")
|> Plot.guides(color: :none)
|> Plot.theme(custom)
```

![Fig. 39 — The custom theme: a white panel, a dark border and dashed minor grid lines.](/charts/2026-11-30-beautiful-plotting-in-giggly/theme-custom.svg)

## Working with lines

`geom_hline/2` and `geom_vline/2` draw lines across the panel. These mark the median temperature and dewpoint:

```elixir
chic
|> Plot.new(%{x: :temp, y: :dewpoint})
|> Plot.geom_point(color: "dodgerblue", alpha: 0.5)
|> Plot.labs(x: "Temperature (°F)", y: "Dewpoint")
|> Plot.geom_vline(xintercept: median_temp, linewidth: 1.5, color: "firebrick", linetype: :dashed)
|> Plot.geom_hline(yintercept: median_dew, linewidth: 1.5, color: "firebrick", linetype: :dashed)
```

![Fig. 40 — Dewpoint against temperature, with dashed lines at the medians.](/charts/2026-11-30-beautiful-plotting-in-giggly/medians.svg)

`geom_abline/2` draws a line from a slope and an intercept, here the regression line, worked out by least squares in the chart script:

```elixir
|> Plot.geom_abline(intercept: intercept, slope: slope, color: "#EE7600", linewidth: 1.5)
|> Plot.labs(title: "y = #{Float.round(slope, 2)} * x + #{Float.round(intercept, 2)}")
```

![Fig. 41 — The regression line, its equation as the title.](/charts/2026-11-30-beautiful-plotting-in-giggly/regression.svg)

`geom_curve/3` draws curves, with an arrowhead if you want one. `curvature:` sets how far a curve bends, and `angle:` which way it leans:

```elixir
|> Plot.geom_curve(%{x: :x, y: :y, xend: :xend, yend: :yend},
  data: %{"x" => [0], "y" => [60], "xend" => [75], "yend" => [0]},
  inherit_aes: false,
  linewidth: 2,
  color: "tan",
  arrow: [length: {0.07, :npc}]
)
|> Plot.geom_curve(%{x: :x, y: :y, xend: :xend, yend: :yend},
  data: %{"x" => [5], "y" => [55], "xend" => [70], "yend" => [5]},
  inherit_aes: false,
  curvature: -0.7,
  angle: 45,
  linewidth: 1,
  color: "#FFB90F",
  arrow: [length: {0.03, :npc}, type: :closed, ends: :both]
)
```

![Fig. 42 — Two curved arrows over the scatter.](/charts/2026-11-30-beautiful-plotting-in-giggly/curves.svg)

## Working with text

`geom_label/3` writes text on a box. These label a 1% sample of each season's days, drawn at random:

```elixir
sample
|> Plot.new(%{x: :date, y: :temp, color: :season})
|> Plot.geom_point()
|> Plot.geom_label(%{label: :season}, hjust: 0.5, vjust: -0.5)
|> Plot.labs(x: "Year", y: "Temperature (°F)")
|> Plot.lims(x: {~D[1997-01-01], ~D[2000-12-31]}, y: {0, 90})
|> Plot.theme(legend_position: :none)
```

![Fig. 43 — A few days, each labeled with its season.](/charts/2026-11-30-beautiful-plotting-in-giggly/labels.svg)

To write a note in just one panel of a faceted plot, give the text layer a table of its own that has the facet's column. The note below has `season` set to Summer, so it appears only in the Summer panel:

```elixir
ann = %{
  "o3" => [30],
  "temp" => [20],
  "season" => Giggly.Factor.new(["Summer"], levels: ["Winter", "Spring", "Summer", "Autumn"]),
  "label" => ["Here is enough space\nfor some annotations."]
}

chic
|> Plot.new(%{x: :o3, y: :temp})
|> Plot.geom_point()
|> Plot.labs(x: "Ozone", y: "Temperature (°F)")
|> Plot.geom_text(%{label: :label}, data: ann, size: 5, fontface: :bold)
|> Plot.facet_wrap(:season)
```

![Fig. 44 — A note in the Summer panel only.](/charts/2026-11-30-beautiful-plotting-in-giggly/facet-annotation.svg)

## Working with coordinates

To turn a boxplot on its side, map the categories to y instead of x, and the boxes lie flat:

```elixir
chic
|> Plot.new(%{x: :o3, y: :season})
|> Plot.geom_boxplot(fill: "indianred")
|> Plot.labs(x: "Ozone", y: "Season")
```

![Fig. 45 — Ozone by season, the boxes lying flat.](/charts/2026-11-30-beautiful-plotting-in-giggly/horizontal.svg)

`scale_y_reverse/2` turns an axis upside down:

```elixir
chic
|> Plot.new(%{x: :date, y: :temp, color: :o3})
|> Plot.geom_point()
|> Plot.labs(x: "Year", y: "Temperature (°F)")
|> Plot.scale_y_reverse()
```

![Fig. 46 — Temperatures with the y axis reversed, colored by ozone.](/charts/2026-11-30-beautiful-plotting-in-giggly/reverse.svg)

And a pie is one stacked bar in radial coordinates, its height mapped to the angle with `theta: :y`. This one shows each season's share of the days with ozone above the median. `shares` has a row per season, its share in `rel`, and `all`, an empty string in every row, so all four share one bar:

```elixir
shares
|> Plot.new(%{x: :all, y: :rel})
|> Plot.geom_col(%{fill: :season}, width: 1, color: :none)
|> Plot.labs(x: "", y: "Proportion of Days Exceeding\nthe Median Ozone Level")
|> Plot.coord_radial(theta: :y, expand: false)
|> Plot.scale_fill_brewer(palette: "Set1", name: "Season:")
|> Plot.theme(axis_ticks: :none, panel_grid: :none)
```

![Fig. 47 — A pie of the seasons' shares of high-ozone days.](/charts/2026-11-30-beautiful-plotting-in-giggly/pie.svg)

## Working with chart types

There's more than one way to show a distribution. First, the boxplot:

```elixir
chic
|> Plot.new(%{x: :season, y: :o3, color: :season})
|> Plot.labs(x: "Season", y: "Ozone")
|> Plot.scale_color_brewer(palette: "Dark2", guide: :none)
|> Plot.geom_boxplot()
```

![Fig. 48 — Ozone by season as boxplots.](/charts/2026-11-30-beautiful-plotting-in-giggly/boxplot.svg)

Jittered points show every day rather than a summary:

```elixir
|> Plot.geom_jitter(width: 0.3, alpha: 0.5)
```

![Fig. 49 — Every day's ozone, jittered.](/charts/2026-11-30-beautiful-plotting-in-giggly/jitter.svg)

A violin with a narrow box inside shows the distribution's shape and its quartiles together:

```elixir
chic
|> Plot.new(%{x: :o3, y: :season, color: :season})
|> Plot.labs(x: "Ozone", y: "Season")
|> Plot.scale_color_brewer(palette: "Dark2", guide: :none)
|> Plot.geom_violin(%{fill: :season}, linewidth: 1, alpha: 0.5)
|> Plot.geom_boxplot(outlier_alpha: 0, coef: 0, color: "#666666", width: 0.2)
|> Plot.scale_fill_brewer(palette: "Dark2", guide: :none)
```

![Fig. 50 — Violins with boxes inside, lying flat.](/charts/2026-11-30-beautiful-plotting-in-giggly/violin-box.svg)

A rug marks every value along an edge:

```elixir
|> Plot.geom_rug(sides: [:right], alpha: 0.3, show_legend: false)
```

![Fig. 51 — A rug of temperatures down the right edge.](/charts/2026-11-30-beautiful-plotting-in-giggly/rug.svg)

A correlation matrix is tiles and text. I computed the correlations in Elixir and kept one triangle. `corm` has a row per tile: the two measures, the correlation, the correlation written to two decimals in `label`, and `light`, whether it's weak enough for dark text. The text color flips to white on dark tiles:

```elixir
corm
|> Plot.new(%{x: :rowname, y: :colname, fill: :corr})
|> Plot.geom_tile()
|> Plot.geom_text(%{label: :label, color: :light})
|> Plot.coord_fixed(expand: false)
|> Plot.scale_color_manual(values: ["white", "black"], guide: :none)
|> Plot.scale_fill_distiller(palette: "PuOr", direction: 1, limits: {-1, 1})
|> Plot.labs(x: :none, y: :none)
|> Plot.theme(panel_border: :none, legend_position: :inside, legend_position_inside: {0.85, 0.8})
```

![Fig. 52 — Correlations between temperature, dewpoint, PM10 and ozone.](/charts/2026-11-30-beautiful-plotting-in-giggly/correlation.svg)

Two-dimensional densities and hexagonal bins:

```elixir
chic
|> Plot.new(%{x: :temp, y: :o3})
|> Plot.geom_density_2d_filled(show_legend: false)
|> Plot.coord_cartesian(expand: false)
|> Plot.labs(x: "Temperature (°F)", y: "Ozone Level")
```

![Fig. 53 — The density of days by temperature and ozone, as filled contours.](/charts/2026-11-30-beautiful-plotting-in-giggly/density.svg)

```elixir
chic
|> Plot.new(%{x: :temp, y: :o3})
|> Plot.geom_hex(color: "#BEBEBE")
|> Plot.scale_fill_distiller(palette: "YlOrRd", direction: 1)
|> Plot.labs(x: "Temperature (°F)", y: "Ozone Level")
```

![Fig. 54 — Days counted in hexagons by temperature and ozone.](/charts/2026-11-30-beautiful-plotting-in-giggly/hex.svg)

Ridge plots come from one of Giggly's neighbors, [gig_ridges](https://hex.pm/packages/gig_ridges), a plugin that adds its own geoms, stats, scales and theme. Each year's temperatures are drawn as a density along its own baseline, and the ridges overlap:

```elixir
chic
|> Plot.new(%{x: :temp, y: :year_factor, fill: :year})
|> GigRidges.geom_density_ridges(alpha: 0.8, color: "white", scale: 2.5, rel_min_height: 0.01)
|> Plot.labs(x: "Temperature (°F)", y: "Year")
|> Plot.guides(fill: :none)
|> GigRidges.theme_ridges()
```

`year_factor` is the year as a `Giggly.Factor`, since a ridge needs a category for its baseline.

![Fig. 55 — A ridge of temperatures for each year.](/charts/2026-11-30-beautiful-plotting-in-giggly/ridges.svg)

A gradient ridge colors each ridge along x, so each part of a season's curve is the color of its temperature:

```elixir
chic
|> Plot.new(%{x: :temp, y: :season, fill: {:after_stat, [:x]}})
|> GigRidges.geom_density_ridges_gradient(scale: 0.9, gradient_lwd: 0.5, color: "black")
|> Plot.scale_fill_viridis_c(option: :plasma, name: "")
|> Plot.labs(x: "Temperature (°F)", y: "Season")
|> GigRidges.theme_ridges(grid: false)
```

![Fig. 56 — A ridge for each season, colored by temperature along it.](/charts/2026-11-30-beautiful-plotting-in-giggly/ridges-gradient.svg)

A cyclical scale cycles through its colors one ridge at a time. `summer_and_winter` is just the summer and winter days, with a `year_season` column such as `"1997 Summer"`. Fill by that, and summer and winter alternate:

```elixir
summer_and_winter
|> Plot.new(%{x: :temp, y: :year, fill: :year_season})
|> GigRidges.geom_density_ridges(alpha: 0.7, rel_min_height: 0.01, color: "white", from: -5, to: 95)
|> GigRidges.scale_fill_cyclical(
  breaks: ["1997 Summer", "1997 Winter"],
  labels: ["Summer", "Winter"],
  values: ["tomato", "dodgerblue"],
  name: "Season:",
  guide: :legend
)
|> GigRidges.theme_ridges(grid: false)
|> Plot.labs(x: "Temperature (°F)", y: "Year")
```

![Fig. 57 — Summer and winter temperatures for each year, in alternating colors.](/charts/2026-11-30-beautiful-plotting-in-giggly/ridges-cyclical.svg)

And `stat_binline/3` draws each ridge as a histogram's outline instead of a density:

```elixir
chic
|> Plot.new(%{x: :temp, y: :year_factor, fill: :year})
|> GigRidges.stat_binline(bins: 25, scale: 0.9, draw_baseline: false)
|> Plot.guides(fill: :none)
|> Plot.theme_minimal()
|> Plot.labs(x: "Temperature (°F)", y: "Year")
```

![Fig. 58 — Each year's temperatures as a histogram ridge.](/charts/2026-11-30-beautiful-plotting-in-giggly/binline.svg)

## Working with ribbons

Here ozone is smoothed with a 30-day running mean, a few lines of Elixir, and `geom_ribbon/3` shades the area under it. `ribbon` is `chic` with the running mean added as `o3run`, and `mino3` and `maxo3` one standard deviation below and above it:

```elixir
ribbon
|> Plot.new(%{x: :date, y: :o3run})
|> Plot.geom_ribbon(%{ymin: {:constant, 0}, ymax: :o3run}, fill: "orange", alpha: 0.4)
|> Plot.geom_line(color: "chocolate", linewidth: 0.8)
|> Plot.labs(x: "Year", y: "Ozone")
```

![Fig. 59 — Ozone's 30-day running mean, shaded underneath.](/charts/2026-11-30-beautiful-plotting-in-giggly/running-mean.svg)

A ribbon can also be a band, here one standard deviation either side of the mean:

```elixir
|> Plot.geom_ribbon(%{ymin: :mino3, ymax: :maxo3},
  alpha: 0.5,
  fill: "#9BCD9B",
  color: "transparent"
)
|> Plot.geom_line(color: "#458B74", linewidth: 0.7)
```

![Fig. 60 — The running mean in a band of one standard deviation.](/charts/2026-11-30-beautiful-plotting-in-giggly/band.svg)

## Working with smoothings

`stat_smooth/2` chooses its method from the data: loess for groups under 1,000 rows, and a GAM above that. With 1,461 days, this is a GAM:

```elixir
chic
|> Plot.new(%{x: :date, y: :temp})
|> Plot.labs(x: "Year", y: "Temperature (°F)")
|> Plot.stat_smooth()
|> Plot.geom_point(color: "#666666", alpha: 0.5)
```

![Fig. 61 — A GAM through the temperatures.](/charts/2026-11-30-beautiful-plotting-in-giggly/smooth.svg)

`method: :lm` draws a straight line:

```elixir
chic
|> Plot.new(%{x: :o3, y: :temp})
|> Plot.labs(x: "Ozone Level", y: "Temperature (°F)")
|> Plot.stat_smooth(method: :lm, se: false, color: "firebrick", linewidth: 1.3)
|> Plot.geom_point(color: "#666666", alpha: 0.5)
```

![Fig. 62 — A straight line through temperature against ozone.](/charts/2026-11-30-beautiful-plotting-in-giggly/smooth-lm.svg)

## What I left out

A few of Cédric's examples aren't here, because Giggly can't draw them yet. Most come from R packages beyond ggplot2: markdown and HTML text and highlighted strips with `ggtext`; labels that push each other apart with `ggrepel`; the sina plot from `ggforce`; contours of interpolated data with `akima`; and the palettes and themes of `ggthemes`, `ggsci`, `rcartocolor`, `scico` and `hrbrthemes`. Giggly's smooths take no `formula:` yet, so the polynomial fit and the GAMs with a chosen number of knots are out too. And the tutorial ends with interactive plots, but Giggly draws SVG with no JavaScript.

I changed a few things to fit the site. Bangers and Playfair Display became Lobster and Source Serif 4, which the site already has. The wide margins are halved and one annotation is smaller, so they fit a 560-pixel plot. The last of the patchwork layouts, seven columns of plots, is too cramped at that width, so it's out. The published CSV has no deaths column, so the correlation matrix leaves deaths out and the straight-line fit is temperature against ozone. And Giggly has no `expand_limits()`, `theme_set()` or `theme_update()`, so the code gets there another way. For a tutorial that covers this much, I'll take that.

Thanks to Cédric for writing the tutorial and for publishing it under a license that allows a redraw like this one.