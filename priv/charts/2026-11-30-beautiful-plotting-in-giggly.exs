alias Giggly.{Figure, Plot}

# Cédric Scherer's "A ggplot2 Tutorial for Beautiful Plotting in R", redrawn in Giggly, plot for
# plot where Giggly can draw it. The data is his Chicago subset of the National Morbidity and
# Mortality Air Pollution Study (NMMAPS), 1997 to 2000, from
# https://cedricscherer.com/data/chicago-nmmaps-custom.csv, kept beside this script.
csv = Path.join(Path.rootname(__ENV__.file), "chicago-nmmaps-custom.csv")

number = fn
  "NA" -> nil
  text -> text |> Float.parse() |> elem(0)
end

[header | lines] = csv |> File.read!() |> String.split("\n", trim: true)
names = String.split(header, ",")

rows =
  Enum.map(lines, fn line ->
    row = names |> Enum.zip(String.split(line, ",")) |> Map.new()

    %{
      date: Date.from_iso8601!(row["date"]),
      temp: number.(row["temp"]),
      o3: number.(row["o3"]),
      dewpoint: number.(row["dewpoint"]),
      pm10: number.(row["pm10"]),
      season: row["season"],
      year: String.to_integer(row["year"])
    }
  end)

seasons = ["Winter", "Spring", "Summer", "Autumn"]

# A table of columns. Seasons are put in calendar order, as the tutorial does once it gets to
# legends; until then they come alphabetically, as ggplot2 orders strings.
table = fn rows, ordered? ->
  columns =
    for key <- [:date, :temp, :o3, :dewpoint, :pm10, :season, :year], into: %{} do
      {Atom.to_string(key), Enum.map(rows, &Map.fetch!(&1, key))}
    end

  if ordered?,
    do: Map.update!(columns, "season", &Giggly.Factor.new(&1, levels: seasons)),
    else: columns
end

chic_abc = table.(rows, false)
chic = table.(rows, true)

# The tutorial sets theme_bw() for everything after its first few plots; Giggly has no
# theme_set(), so each plot below takes it here.
bw = &Plot.theme_bw/1
size = [width: 560, height: 340]
draw = fn plot -> Giggly.to_svg(plot, size) end
draw_at = fn plot, options -> Giggly.to_svg(plot, Keyword.merge(size, options)) end

temp_plot = fn -> chic |> Plot.new(%{x: :date, y: :temp}) |> bw.() end

firebrick = fn ->
  temp_plot.()
  |> Plot.geom_point(color: "firebrick")
  |> Plot.labs(x: "Year", y: "Temperature (°F)")
end

charts = %{}

## A default plot

charts =
  Map.merge(charts, %{
    "default" =>
      chic_abc |> Plot.new(%{x: :date, y: :temp}) |> Plot.geom_point() |> draw.(),
    "styled" =>
      chic_abc
      |> Plot.new(%{x: :date, y: :temp})
      |> Plot.geom_point(color: "firebrick", shape: :diamond, size: 2)
      |> Plot.geom_line(color: "firebrick", linetype: :dotted, linewidth: 0.3)
      |> draw.()
  })

## Axes

charts =
  Map.merge(charts, %{
    "axis-titles" =>
      firebrick.()
      |> Plot.theme(
        axis_title_x: [margin: [top: 10], size: 15],
        axis_title_y: [margin: [right: 10], size: 15]
      )
      |> draw.(),
    "axis-title-style" =>
      firebrick.()
      |> Plot.theme(
        axis_title: [color: "sienna", size: 15, face: :bold],
        axis_title_y: [color: "orangered", face: :bold_italic]
      )
      |> draw.(),
    "axis-text" =>
      firebrick.()
      |> Plot.theme(axis_text_x: [angle: 50, vjust: 1, hjust: 1, size: 12])
      |> draw.(),
    "ylim" => firebrick.() |> Plot.ylim(0, 50) |> draw.()
  })

chic_high = rows |> Enum.filter(&(&1.temp > 25 and &1.o3 > 20)) |> table.(true)

# rnorm(sd = 20), from a fixed seed so the chart is the same each time it's drawn.
:rand.seed(:exsss, {2019, 8, 5})
noisy = Map.put(chic, "noisy", Enum.map(chic["temp"], &(&1 + 20 * :rand.normal())))

charts =
  Map.merge(charts, %{
    "origin" =>
      chic_high
      |> Plot.new(%{x: :temp, y: :o3})
      |> bw.()
      |> Plot.geom_point(color: "darkcyan")
      |> Plot.labs(x: "Temperature higher than 25°F", y: "Ozone higher than 20 ppb")
      |> Plot.scale_x_continuous(limits: {0, nil}, expand: [mult: 0, add: 0])
      |> Plot.scale_y_continuous(limits: {0, nil}, expand: [mult: 0, add: 0])
      |> Plot.coord_cartesian(clip: :off)
      |> draw.(),
    "fixed" =>
      noisy
      |> Plot.new(%{x: :temp, y: :noisy})
      |> bw.()
      |> Plot.geom_point(color: "sienna")
      |> Plot.labs(x: "Temperature (°F)", y: "Temperature (°F)\n+ random noise")
      |> Plot.lims(x: {0, 100}, y: {0, 150})
      |> Plot.coord_fixed(ratio: 1 / 5)
      |> draw_at.(height: 220),
    "label-function" =>
      temp_plot.()
      |> Plot.geom_point(color: "firebrick")
      |> Plot.labs(x: "Year", y: :none)
      |> Plot.scale_y_continuous(
        labels: fn breaks -> Enum.map(breaks, &"#{round(&1)} Degrees Fahrenheit") end
      )
      |> draw.()
  })

## Titles

# Bangers and Playfair Display aren't in the site's fonts; Lobster and Source Serif 4 stand in.
for {family, file} <- [
      {"Source Serif 4", "SourceSerif4-Regular.otf.woff2"},
      {"Lobster", "Lobster-Regular.ttf"}
    ] do
  {:ok, font} = Pica.load(File.read!(Path.join("priv/static/fonts", file)))
  :ok = Pica.register(family, plain: font)
end

charts =
  Map.merge(charts, %{
    "titles" =>
      firebrick.()
      |> Plot.labs(
        title: "Temperatures in Chicago",
        subtitle: "Seasonal pattern of daily temperatures from 1997 to 2001",
        caption: "Data: NMMAPS",
        tag: "Fig. 1"
      )
      |> draw.(),
    "title-position" =>
      temp_plot.()
      |> Plot.geom_point(color: "firebrick")
      |> Plot.scale_y_continuous(
        labels: fn breaks -> Enum.map(breaks, &"#{round(&1)} Degrees Fahrenheit") end
      )
      |> Plot.labs(
        x: "Year",
        y: :none,
        title: "Temperatures in Chicago between 1997 and 2001 in Degrees Fahrenheit",
        caption: "Data: NMMAPS"
      )
      |> Plot.theme(
        plot_title: [size: 12, face: :bold_italic],
        plot_caption: [hjust: 0],
        plot_title_position: :plot,
        plot_caption_position: :plot
      )
      |> draw.(),
    "fonts" =>
      firebrick.()
      |> Plot.labs(
        title: "Temperatures in Chicago",
        subtitle: "Daily temperatures in °F from 1997 to 2001"
      )
      |> Plot.theme(
        plot_title: [family: "Lobster", hjust: 0.5, size: 25],
        plot_subtitle: [family: "Source Serif 4", hjust: 0.5, size: 15]
      )
      |> draw.()
  })

## Legends

season_plot = fn data ->
  data
  |> Plot.new(%{x: :date, y: :temp, color: :season})
  |> bw.()
  |> Plot.geom_point()
  |> Plot.labs(x: "Year", y: "Temperature (°F)")
end

chocolate = [family: "Source Serif 4", color: "chocolate", size: 14, face: :bold]

charts =
  Map.merge(charts, %{
    "legend" => season_plot.(chic_abc) |> draw.(),
    "legend-top" =>
      season_plot.(chic_abc)
      |> Plot.labs(color: :none)
      |> Plot.theme(legend_position: :top)
      |> draw.(),
    "legend-inside" =>
      season_plot.(chic_abc)
      |> Plot.theme(
        legend_position: :inside,
        legend_position_inside: {0.5, 0.97},
        legend_direction: :horizontal,
        legend_background: [fill: "transparent"]
      )
      |> draw.(),
    "legend-labels" =>
      season_plot.(chic)
      |> Plot.scale_color_discrete(
        name: "Seasons:",
        labels: ["Dec—Feb", "Mar—May", "Jun—Aug", "Sep—Nov"]
      )
      |> Plot.theme(legend_title: chocolate)
      |> draw.(),
    "legend-keys" =>
      season_plot.(chic)
      |> Plot.scale_color_discrete(name: "Seasons:")
      |> Plot.guides(color: {:legend, override_aes: [size: 6]})
      |> Plot.theme(legend_key: [fill: :none], legend_title: Keyword.delete(chocolate, :family))
      |> draw.(),
    "legend-manual" =>
      chic
      |> Plot.new(%{x: :date, y: :o3})
      |> bw.()
      |> Plot.geom_line(%{color: {:constant, "line"}})
      |> Plot.geom_point(%{color: {:constant, "points"}})
      |> Plot.labs(x: "Year", y: "Ozone")
      |> Plot.scale_color_manual(name: :none, values: %{"points" => "#EE7600", "line" => "#BEBEBE"})
      |> Plot.guides(color: {:legend, override_aes: [linetype: [1, 0], shape: [:none, 16]]})
      |> draw.(),
    "legend-colorbar" =>
      chic
      |> Plot.new(%{x: :date, y: :temp, color: :temp})
      |> bw.()
      |> Plot.geom_point()
      |> Plot.labs(x: "Year", y: "Temperature (°F)", color: "Temperature (°F)")
      |> draw.(),
    "legend-colorsteps" =>
      chic
      |> Plot.new(%{x: :date, y: :temp, color: :temp})
      |> bw.()
      |> Plot.geom_point()
      |> Plot.labs(x: "Year", y: "Temperature (°F)", color: "Temperature (°F)")
      |> Plot.guides(color: :colorsteps)
      |> draw.()
  })

## Backgrounds and grid lines

charts =
  Map.merge(charts, %{
    "grid" =>
      firebrick.()
      |> Plot.theme(
        panel_background: [fill: "#E5E5E5"],
        panel_grid_major: [color: "#1A1A1A", linewidth: 0.5],
        panel_grid_minor: [color: "#B3B3B3", linewidth: 0.25]
      )
      |> draw.(),
    "breaks" =>
      firebrick.()
      |> Plot.scale_y_continuous(breaks: Enum.to_list(0..100//10), minor_breaks: Enum.map(0..40, &(&1 * 2.5)))
      |> draw.(),
    "plot-background" =>
      firebrick.()
      |> Plot.theme(
        panel_background: [fill: :none],
        plot_background: [fill: "#999999", color: "#4D4D4D", linewidth: 2]
      )
      |> draw.(),
    "margins" =>
      firebrick.()
      |> Plot.theme(
        plot_background: [fill: "#999999"],
        plot_margin: [top: {0.5, :cm}, right: {1.5, :cm}, bottom: {0.5, :cm}, left: {4, :cm}]
      )
      |> draw.()
  })

## Multi-panel plots

green = fn ->
  temp_plot.()
  |> Plot.geom_point(color: "#458B00", alpha: 0.3)
  |> Plot.labs(x: "Year", y: "Temperature (°F)")
  |> Plot.theme(axis_text_x: [angle: 45, vjust: 1, hjust: 1])
end

charts =
  Map.merge(charts, %{
    "facet-row" => green.() |> Plot.facet_wrap(:year, nrow: 1) |> draw_at.(height: 260),
    "facet-free" => green.() |> Plot.facet_wrap(:year, nrow: 2, scales: :free) |> draw_at.(height: 420),
    "facet-grid" =>
      temp_plot.()
      |> Plot.geom_point(color: "orangered", alpha: 0.3)
      |> Plot.theme(axis_text_x: [angle: 45, vjust: 1, hjust: 1])
      |> Plot.labs(x: "Year", y: "Temperature (°F)")
      |> Plot.facet_grid(rows: :year, cols: :season)
      |> draw_at.(height: 520),
    "strips" =>
      green.()
      |> Plot.facet_wrap(:year, nrow: 1, scales: :free_x)
      |> Plot.theme(
        strip_text: [face: :bold, color: "#458B00", hjust: 0, size: 20],
        strip_background: [fill: "#66CD00", linetype: :dotted]
      )
      |> draw_at.(height: 280)
  })

## Combining plots

# The tutorial's p1 and p2, put together with patchwork, cowplot and gridExtra; Giggly.Figure
# draws the same arrangements.
p1 =
  chic
  |> Plot.new(%{x: :date, y: :temp, color: :season})
  |> bw.()
  |> Plot.geom_point()
  |> Plot.geom_rug()
  |> Plot.labs(x: "Year", y: "Temperature (°F)")

p2 =
  chic
  |> Plot.new(%{x: :date, y: :o3})
  |> bw.()
  |> Plot.geom_line(color: "#BEBEBE")
  |> Plot.geom_point(color: "#EE7600")
  |> Plot.labs(x: "Year", y: "Ozone")

charts =
  Map.merge(charts, %{
    "figure-row" => [p1, p2] |> Figure.arrange() |> draw_at.(height: 280),
    "figure-column" => [p1, p2] |> Figure.arrange(columns: 1) |> draw_at.(height: 520),
    "figure-areas" =>
      [g: green.(), p2: p2, p1: p1]
      |> Figure.arrange(areas: [[:g, :p2], [:p1, :p1]])
      |> draw_at.(height: 520)
  })

## Colors

seasonal = fn -> season_plot.(chic) |> Plot.labs(color: :none) end

by_temp = fn ->
  chic
  |> Plot.new(%{x: :date, y: :temp, color: :temp})
  |> bw.()
  |> Plot.geom_point()
  |> Plot.labs(x: "Year", y: "Temperature (°F)", color: "Temperature (°F):")
end

mid = Enum.sum(chic["temp"]) / length(chic["temp"])

charts =
  Map.merge(charts, %{
    "bars" =>
      chic
      |> Plot.new(%{x: :year})
      |> bw.()
      |> Plot.geom_bar(%{fill: :season}, color: "#BEBEBE", linewidth: 2)
      |> Plot.labs(x: "Year", y: "Observations", fill: "Season:")
      |> draw.(),
    "manual-colors" =>
      seasonal.()
      |> Plot.scale_color_manual(
        values: ["#104E8B", "#6E8B3D", "#9A32CD", "#FFC125"]
      )
      |> draw.(),
    "brewer" => seasonal.() |> Plot.scale_color_brewer(palette: "Set1") |> draw.(),
    "gradient2" =>
      by_temp.()
      |> Plot.scale_color_gradient2(midpoint: mid, low: "#dd8a0b", mid: "#EBEBEB", high: "#32a676")
      |> draw.(),
    "viridis" =>
      [viridis: "'viridis' (default)", inferno: "'inferno'", plasma: "'plasma'", cividis: "'cividis'"]
      |> Enum.map(fn {option, title} ->
        by_temp.()
        |> Plot.scale_color_viridis_c(option: option)
        |> Plot.labs(title: title)
        |> Plot.theme(legend_position: :bottom, legend_title_position: :top)
      end)
      |> Figure.arrange(columns: 2)
      |> draw_at.(height: 560),
    # colorspace's lighten() and desaturate() take shares; Scales' lighter/2 and saturate/2 move
    # HSL's 0-to-100 lightness and saturation, so these amounts only come near the tutorial's.
    "after-scale" =>
      temp_plot.()
      |> Plot.geom_boxplot(
        %{
          color: :season,
          fill:
            {:after_scale,
             [
               {&Scales.ColorOperations.saturate/2,
                [{&Scales.ColorOperations.lighter/2, [:color, 30]}, -30]}
             ]}
        },
        linewidth: 1
      )
      |> Plot.scale_color_brewer(palette: "Dark2", guide: :none)
      |> Plot.labs(x: "Year", y: "Temperature (°F)")
      |> draw.()
  })

## Themes

# A theme of one's own, kept as a value: the tutorial's theme_custom(), cut to the settings that
# change what theme_gray() draws.
half_line = 6

custom =
  Plot.theme_gray(base_size: 12)
  |> Plot.theme(
    axis_text: [size: {:rel, 1.1}, color: "#4D4D4D"],
    axis_ticks: [color: "#4D4D4D", linewidth: 0.7],
    axis_ticks_length: half_line / 1.5,
    axis_title: [size: {:rel, 1.3}, face: :bold],
    legend_key: [fill: "#F2F2F2", color: "white"],
    panel_background: [fill: "white", color: :none],
    panel_border: [color: "#4D4D4D", fill: :none, linewidth: 0.7],
    panel_grid_major: [color: "#E5E5E5", linewidth: 1],
    panel_grid_minor: [color: "#E5E5E5", linewidth: 0.5, linetype: :dashed],
    strip_background: [fill: "white", color: "#4D4D4D"],
    plot_title: [size: {:rel, 1.8}, hjust: 0.5, face: :bold, margin: [bottom: half_line * 1.2]],
    plot_margin: 12
  )

charts =
  Map.merge(charts, %{
    "theme-minimal" =>
      chic
      |> Plot.new(%{x: :temp, y: :o3})
      |> Plot.theme_minimal()
      |> Plot.geom_point()
      |> Plot.labs(
        x: "Temperature (°F)",
        y: "Ozone",
        title: "Temperature and Ozone Levels in Chicago"
      )
      |> draw.(),
    "theme-custom" =>
      chic
      |> Plot.new(%{x: :date, y: :temp, color: :season})
      |> Plot.geom_point()
      |> Plot.labs(x: "Year", y: "Temperature (°F)", title: "Temperatures in Chicago")
      |> Plot.guides(color: :none)
      |> Plot.theme(custom)
      |> draw.()
  })

## Lines

dew = fn ->
  chic
  |> Plot.new(%{x: :temp, y: :dewpoint})
  |> bw.()
  |> Plot.geom_point(color: "dodgerblue", alpha: 0.5)
  |> Plot.labs(x: "Temperature (°F)", y: "Dewpoint")
end

median = fn values ->
  sorted = Enum.sort(values)
  n = length(sorted)

  if rem(n, 2) == 1,
    do: Enum.at(sorted, div(n, 2)),
    else: (Enum.at(sorted, div(n, 2) - 1) + Enum.at(sorted, div(n, 2))) / 2
end

mean = fn values -> Enum.sum(values) / length(values) end

# lm(dewpoint ~ temp), by least squares.
{xs, ys} = {chic["temp"], chic["dewpoint"]}
{mx, my} = {mean.(xs), mean.(ys)}

slope =
  Enum.zip_reduce(xs, ys, 0, fn x, y, acc -> acc + (x - mx) * (y - my) end) /
    Enum.reduce(xs, 0, fn x, acc -> acc + (x - mx) ** 2 end)

intercept = my - slope * mx

curve = %{"x" => [0], "y" => [60], "xend" => [75], "yend" => [0]}

charts =
  Map.merge(charts, %{
    "medians" =>
      dew.()
      |> Plot.geom_vline(xintercept: median.(xs), linewidth: 1.5, color: "firebrick", linetype: :dashed)
      |> Plot.geom_hline(yintercept: median.(ys), linewidth: 1.5, color: "firebrick", linetype: :dashed)
      |> draw.(),
    "regression" =>
      dew.()
      |> Plot.geom_abline(intercept: intercept, slope: slope, color: "#EE7600", linewidth: 1.5)
      |> Plot.labs(title: "y = #{Float.round(slope, 2)} * x + #{Float.round(intercept, 2)}")
      |> draw.(),
    "curves" =>
      dew.()
      |> Plot.geom_curve(%{x: :x, y: :y, xend: :xend, yend: :yend},
        data: curve,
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
      |> draw.()
  })

## Text

# One percent of each season's days, drawn at random from a fixed seed.
:rand.seed(:exsss, {2020, 2020, 2020})

sample =
  rows
  |> Enum.group_by(& &1.season)
  |> Enum.flat_map(fn {_season, days} -> days |> Enum.shuffle() |> Enum.take(round(length(days) * 0.01)) end)
  |> table.(true)

ozone = fn ->
  chic
  |> Plot.new(%{x: :o3, y: :temp})
  |> bw.()
  |> Plot.geom_point()
  |> Plot.labs(x: "Ozone", y: "Temperature (°F)")
end

ann = %{
  "o3" => [30],
  "temp" => [20],
  "season" => Giggly.Factor.new(["Summer"], levels: seasons),
  "label" => ["Here is enough space\nfor some annotations."]
}

charts =
  Map.merge(charts, %{
    "labels" =>
      sample
      |> Plot.new(%{x: :date, y: :temp, color: :season})
      |> bw.()
      |> Plot.geom_point()
      |> Plot.geom_label(%{label: :season}, hjust: 0.5, vjust: -0.5)
      |> Plot.labs(x: "Year", y: "Temperature (°F)")
      |> Plot.lims(x: {~D[1997-01-01], ~D[2000-12-31]}, y: {0, 90})
      |> Plot.theme(legend_position: :none)
      |> draw.(),
    "facet-annotation" =>
      ozone.()
      |> Plot.geom_text(%{label: :label}, data: ann, size: 5, fontface: :bold)
      |> Plot.facet_wrap(:season)
      |> draw_at.(height: 440)
  })

## Coordinates

median_o3 = median.(chic["o3"])
above = Enum.filter(rows, &(&1.o3 > median_o3))

shares = %{
  "season" => Giggly.Factor.new(seasons, levels: seasons),
  "rel" => Enum.map(seasons, fn s -> Enum.count(above, &(&1.season == s)) / length(above) end),
  "all" => List.duplicate("", 4)
}

charts =
  Map.merge(charts, %{
    "horizontal" =>
      chic
      |> Plot.new(%{x: :o3, y: :season})
      |> bw.()
      |> Plot.geom_boxplot(fill: "indianred")
      |> Plot.labs(x: "Ozone", y: "Season")
      |> draw.(),
    "reverse" =>
      chic
      |> Plot.new(%{x: :date, y: :temp, color: :o3})
      |> bw.()
      |> Plot.geom_point()
      |> Plot.labs(x: "Year", y: "Temperature (°F)")
      |> Plot.scale_y_reverse()
      |> draw.(),
    "pie" =>
      shares
      |> Plot.new(%{x: :all, y: :rel})
      |> bw.()
      |> Plot.geom_col(%{fill: :season}, width: 1, color: :none)
      |> Plot.labs(x: "", y: "Proportion of Days Exceeding\nthe Median Ozone Level")
      |> Plot.coord_radial(theta: :y, expand: false)
      |> Plot.scale_fill_brewer(palette: "Set1", name: "Season:")
      |> Plot.theme(axis_ticks: :none, panel_grid: :none)
      |> draw_at.(height: 380)
  })

## Chart types

dark2 = fn ->
  chic
  |> Plot.new(%{x: :season, y: :o3, color: :season})
  |> bw.()
  |> Plot.labs(x: "Season", y: "Ozone")
  |> Plot.scale_color_brewer(palette: "Dark2", guide: :none)
end

# The correlation of each pair of the four measures, over the days that have both.
measures = ["temp", "dewpoint", "pm10", "o3"]

pearson = fn a, b ->
  pairs = Enum.zip(chic[a], chic[b]) |> Enum.reject(fn {x, y} -> is_nil(x) or is_nil(y) end)
  {xs, ys} = Enum.unzip(pairs)
  {mx, my} = {mean.(xs), mean.(ys)}
  cov = Enum.zip_reduce(xs, ys, 0, fn x, y, acc -> acc + (x - mx) * (y - my) end)
  sx = :math.sqrt(Enum.reduce(xs, 0, fn x, acc -> acc + (x - mx) ** 2 end))
  sy = :math.sqrt(Enum.reduce(ys, 0, fn y, acc -> acc + (y - my) ** 2 end))
  min(cov / (sx * sy), 1.0)
end

# The lower triangle and the diagonal, as corrr::shave() leaves it.
cells =
  for {a, i} <- Enum.with_index(measures), {b, j} <- Enum.with_index(measures), j >= i do
    {a, b, pearson.(a, b)}
  end

corm = %{
  "rowname" => Giggly.Factor.new(Enum.map(cells, &elem(&1, 0)), levels: measures),
  "colname" => Giggly.Factor.new(Enum.map(cells, &elem(&1, 1)), levels: Enum.reverse(measures)),
  "corr" => Enum.map(cells, &elem(&1, 2)),
  "label" => Enum.map(cells, &:erlang.float_to_binary(elem(&1, 2), decimals: 2)),
  "light" => Enum.map(cells, &(abs(elem(&1, 2)) < 0.75))
}

# A 30-day running mean of ozone, centred as stats::filter(sides = 2) centres an even window:
# 14 days back and 15 ahead, nil where the window runs off either end.
o3 = List.to_tuple(chic["o3"])
n = tuple_size(o3)

o3run =
  for i <- 0..(n - 1) do
    if i - 14 < 0 or i + 15 > n - 1,
      do: nil,
      else: Enum.sum(for k <- (i - 14)..(i + 15), do: elem(o3, k)) / 30
  end

run_values = Enum.reject(o3run, &is_nil/1)
sd = :math.sqrt(Enum.reduce(run_values, 0, fn v, acc -> acc + (v - mean.(run_values)) ** 2 end) / (length(run_values) - 1))

ribbon =
  chic
  |> Map.put("o3run", o3run)
  |> Map.put("mino3", Enum.map(o3run, &(&1 && &1 - sd)))
  |> Map.put("maxo3", Enum.map(o3run, &(&1 && &1 + sd)))

charts =
  Map.merge(charts, %{
    "boxplot" => dark2.() |> Plot.geom_boxplot() |> draw.(),
    "jitter" => dark2.() |> Plot.geom_jitter(width: 0.3, alpha: 0.5) |> draw.(),
    "violin-box" =>
      chic
      |> Plot.new(%{x: :o3, y: :season, color: :season})
      |> bw.()
      |> Plot.labs(x: "Ozone", y: "Season")
      |> Plot.scale_color_brewer(palette: "Dark2", guide: :none)
      |> Plot.geom_violin(%{fill: :season}, linewidth: 1, alpha: 0.5)
      |> Plot.geom_boxplot(outlier_alpha: 0, coef: 0, color: "#666666", width: 0.2)
      |> Plot.scale_fill_brewer(palette: "Dark2", guide: :none)
      |> draw.(),
    "rug" =>
      season_plot.(chic)
      |> Plot.geom_rug(sides: [:right], alpha: 0.3, show_legend: false)
      |> Plot.theme(legend_position: :none)
      |> draw.(),
    "correlation" =>
      corm
      |> Plot.new(%{x: :rowname, y: :colname, fill: :corr})
      |> bw.()
      |> Plot.geom_tile()
      |> Plot.geom_text(%{label: :label, color: :light})
      |> Plot.coord_fixed(expand: false)
      |> Plot.scale_color_manual(values: ["white", "black"], guide: :none)
      |> Plot.scale_fill_distiller(palette: "PuOr", direction: 1, limits: {-1, 1})
      |> Plot.labs(x: :none, y: :none)
      |> Plot.theme(
        panel_border: :none,
        legend_position: :inside,
        legend_position_inside: {0.85, 0.8}
      )
      |> draw_at.(height: 400),
    "density" =>
      chic
      |> Plot.new(%{x: :temp, y: :o3})
      |> bw.()
      |> Plot.geom_density_2d_filled(show_legend: false)
      |> Plot.coord_cartesian(expand: false)
      |> Plot.labs(x: "Temperature (°F)", y: "Ozone Level")
      |> draw.(),
    "hex" =>
      chic
      |> Plot.new(%{x: :temp, y: :o3})
      |> bw.()
      |> Plot.geom_hex(color: "#BEBEBE")
      |> Plot.scale_fill_distiller(palette: "YlOrRd", direction: 1)
      |> Plot.labs(x: "Temperature (°F)", y: "Ozone Level")
      |> draw.(),
    "running-mean" =>
      ribbon
      |> Plot.new(%{x: :date, y: :o3run})
      |> bw.()
      |> Plot.geom_ribbon(%{ymin: {:constant, 0}, ymax: :o3run}, fill: "orange", alpha: 0.4)
      |> Plot.geom_line(color: "chocolate", linewidth: 0.8)
      |> Plot.labs(x: "Year", y: "Ozone")
      |> draw.(),
    "band" =>
      ribbon
      |> Plot.new(%{x: :date, y: :o3run})
      |> bw.()
      |> Plot.geom_ribbon(%{ymin: :mino3, ymax: :maxo3},
        alpha: 0.5,
        fill: "#9BCD9B",
        color: "transparent"
      )
      |> Plot.geom_line(color: "#458B74", linewidth: 0.7)
      |> Plot.labs(x: "Year", y: "Ozone")
      |> draw.()
  })

## Ridge plots, with gig_ridges

years = Map.put(chic, "year_factor", Giggly.Factor.new(chic["year"]))

summer_and_winter =
  rows
  |> Enum.filter(&(&1.season in ["Summer", "Winter"]))
  |> table.(true)
  |> then(fn t ->
    Map.put(t, "year_season", Enum.zip_with(t["year"], t["season"], &"#{&1} #{&2}"))
  end)

charts =
  Map.merge(charts, %{
    "ridges" =>
      years
      |> Plot.new(%{x: :temp, y: :year_factor, fill: :year})
      |> GigRidges.geom_density_ridges(alpha: 0.8, color: "white", scale: 2.5, rel_min_height: 0.01)
      |> Plot.labs(x: "Temperature (°F)", y: "Year")
      |> Plot.guides(fill: :none)
      |> GigRidges.theme_ridges()
      |> draw.(),
    "ridges-gradient" =>
      chic
      |> Plot.new(%{x: :temp, y: :season, fill: {:after_stat, [:x]}})
      |> GigRidges.geom_density_ridges_gradient(scale: 0.9, gradient_lwd: 0.5, color: "black")
      |> Plot.scale_fill_viridis_c(option: :plasma, name: "")
      |> Plot.labs(x: "Temperature (°F)", y: "Season")
      |> GigRidges.theme_ridges(grid: false)
      |> draw.(),
    "ridges-cyclical" =>
      summer_and_winter
      |> Plot.new(%{x: :temp, y: :year, fill: :year_season})
      |> GigRidges.geom_density_ridges(
        alpha: 0.7,
        rel_min_height: 0.01,
        color: "white",
        from: -5,
        to: 95
      )
      |> GigRidges.scale_fill_cyclical(
        breaks: ["1997 Summer", "1997 Winter"],
        labels: ["Summer", "Winter"],
        values: ["tomato", "dodgerblue"],
        name: "Season:",
        guide: :legend
      )
      |> GigRidges.theme_ridges(grid: false)
      |> Plot.labs(x: "Temperature (°F)", y: "Year")
      |> draw.(),
    "binline" =>
      years
      |> Plot.new(%{x: :temp, y: :year_factor, fill: :year})
      |> GigRidges.stat_binline(bins: 25, scale: 0.9, draw_baseline: false)
      |> Plot.guides(fill: :none)
      |> Plot.theme_minimal()
      |> Plot.labs(x: "Temperature (°F)", y: "Year")
      |> draw.()
  })

## Smoothings

charts =
  Map.merge(charts, %{
    "smooth" =>
      temp_plot.()
      |> Plot.labs(x: "Year", y: "Temperature (°F)")
      |> Plot.stat_smooth()
      |> Plot.geom_point(color: "#666666", alpha: 0.5)
      |> draw.(),
    "smooth-lm" =>
      chic
      |> Plot.new(%{x: :o3, y: :temp})
      |> bw.()
      |> Plot.labs(x: "Ozone Level", y: "Temperature (°F)")
      |> Plot.stat_smooth(method: :lm, se: false, color: "firebrick", linewidth: 1.3)
      |> Plot.geom_point(color: "#666666", alpha: 0.5)
      |> draw.()
  })

charts
