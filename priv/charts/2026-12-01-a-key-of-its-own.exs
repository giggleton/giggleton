alias Giggly.{Figure, Plot}

# The bar grid from my Tidy Tuesday notebook for 2026-11-24 (filming locations), drawn twice: as
# the notebook drew it in Giggly 0.3, its key faked inside the panels, and with Giggly 0.4's
# figures, the key a drawing of its own beside the legend. The notebook builds the table with
# Explorer from the week's three CSVs; leader-history.csv beside this script is that table,
# written once by the same pipeline, so the site needs no Explorer. One row per place and decade:
# productions filmed there (n), as a % of the decade's leader, the place's status that decade,
# the decade's total productions, and the row order the notebook sorts places by.
csv = Path.join(Path.rootname(__ENV__.file), "leader-history.csv")
[header | lines] = csv |> File.read!() |> String.split("\n", trim: true)
keys = String.split(header, ",")

rows =
  Enum.map(lines, fn line ->
    row = keys |> Enum.zip(String.split(line, ",")) |> Map.new()

    %{
      place: row["place"],
      decade: String.to_integer(row["decade"]),
      # The notebook negates the order for its dot grid; facet rows run top down, so un-negate.
      row_order: -String.to_integer(row["order"]),
      n: String.to_integer(row["n"]),
      vs_leader: row["vs_leader"] |> Float.parse() |> elem(0),
      status: row["status"],
      total: String.to_integer(row["total"]),
      full: 100.0
    }
  end)

# Giggly takes a table as a map of columns.
columns = fn rows ->
  rows |> hd() |> Map.keys() |> Map.new(fn key -> {key, Enum.map(rows, &Map.fetch!(&1, key))} end)
end

cream = "#F5EEDC"
navy = "#1B2A4A"
burgundy = "#800020"
track_color = "#E6DCC3"
key_color = "#595959"

# Fira Sans and Bitstream Charter are found among this machine's installed fonts, as the notebook
# finds them, and drawn as outlines, so the SVGs look the same where they aren't installed.
theme_options = [paper: cream, base_family: "Fira Sans", header_family: "Bitstream Charter"]

status_colors = %{
  "Leader that decade" => burgundy,
  "Rest of the top 5" => navy,
  "Below the top 5" => "#A6A6A6"
}

status_order = ["Leader that decade", "Rest of the top 5", "Below the top 5"]
decade_breaks = Enum.to_list(1930..2020//10)
decade_labels = Enum.map(decade_breaks, &"#{&1}s")

# Leader bars get a fraction: the leader's productions over the decade's total, with a short rule
# between them (y positions are on the bar's 0-100 scale).
leader_bars =
  for row <- rows, row.status == "Leader that decade" do
    Map.merge(row, %{
      rule_from: row.decade - 2.2,
      rule_to: row.decade + 2.2,
      count_y: 74.0,
      rule_y: 50.0,
      total_y: 26.0
    })
  end

# The bars every version draws: a pale 100% track behind each bar, and the leader's fraction.
bars = fn ->
  rows
  |> columns.()
  |> Plot.new(%{x: :decade, y: :vs_leader, fill: :status})
  |> Plot.geom_col(%{y: :full}, fill: track_color, width: 8)
  |> Plot.geom_col(width: 8)
  |> Plot.geom_text(%{y: :count_y, label: :n}, data: columns.(leader_bars), color: cream, size: 2.9)
  |> Plot.geom_segment(%{x: :rule_from, xend: :rule_to, y: :rule_y, yend: :rule_y},
    data: columns.(leader_bars),
    color: cream,
    linewidth: 0.4
  )
  |> Plot.geom_text(%{y: :total_y, label: :total},
    data: columns.(leader_bars),
    color: cream,
    size: 2.9
  )
end

## Before: the notebook's key, faked inside the panels

# The key sits in the margin just below the legend, which is centred beside the middle rows: a
# pale track explaining the 0-100 scale, and a burgundy box explaining the leader fraction. Each
# is drawn in a facet row of its own, past the last decade.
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

note = fn row, text, x, y -> Map.merge(row, %{note: text, note_x: x, note_y: y}) end

scale_labels = [
  note.(scale_row, "100", key_x, 84.0 - key_drop),
  note.(scale_row, "0", key_x, 16.0 - key_drop)
]

scale_note = [note.(scale_row, "% of leader", key_x + 5.5, 50.0 - key_drop)]

fraction_labels = [
  note.(fraction_row, "leader", key_x, 82.0 - key_drop),
  note.(fraction_row, "decade\ntotal", key_x, 34.0 - key_drop)
]

fraction_rule = [
  Map.merge(fraction_row, %{rule_from: key_x - 2.2, rule_to: key_x + 2.2, rule_y: 62.0 - key_drop})
]

notebook =
  bars.()
  # holds the x axis at its width before the key boxes were narrowed, so the
  # legend_box_spacing tuned below still lines the legend up with the key
  |> Plot.annotate(:blank, x: 2043.5, y: 0)
  |> Plot.geom_rect(%{xmin: :box_from, xmax: :box_to, ymin: :box_bottom, ymax: :box_top},
    data: columns.([key_box.(scale_row)]),
    fill: track_color,
    inherit_aes: false
  )
  |> Plot.geom_rect(%{xmin: :box_from, xmax: :box_to, ymin: :box_bottom, ymax: :box_top},
    data: columns.([key_box.(fraction_row)]),
    fill: burgundy,
    inherit_aes: false
  )
  |> Plot.geom_text(%{x: :note_x, y: :note_y, label: :note},
    data: columns.(scale_labels),
    color: key_color,
    size: 2.6
  )
  |> Plot.geom_text(%{x: :note_x, y: :note_y, label: :note},
    data: columns.(scale_note),
    color: "black",
    size: 4,
    hjust: 0
  )
  |> Plot.geom_text(%{x: :note_x, y: :note_y, label: :note},
    data: columns.(fraction_labels),
    color: cream,
    size: 2.4,
    lineheight: 0.9
  )
  |> Plot.geom_segment(%{x: :rule_from, xend: :rule_to, y: :rule_y, yend: :rule_y},
    data: columns.(fraction_rule),
    color: cream,
    linewidth: 0.4
  )
  |> Plot.facet_grid(rows: {:reorder, [:place, :row_order]}, switch: :y)
  |> Plot.scale_fill_manual(values: status_colors, breaks: status_order)
  |> Plot.scale_x_continuous(breaks: decade_breaks, labels: decade_labels)
  |> Plot.coord_cartesian(ylim: {0, 100}, expand: [bottom: false], clip: :off)
  |> Plot.labs(title: "Top-5 Locations Over The Decades", x: :none, y: :none, fill: :none)
  |> Plot.theme_minimal(theme_options)
  |> Plot.theme(
    strip_text_y_left: [angle: 0, hjust: 1, vjust: 0.5, size: 18],
    strip_placement: :outside,
    panel_spacing_y: {8, :pt},
    panel_grid: :none,
    axis_title_x: [margin: [top: 15]],
    axis_text_x: [size: 10],
    axis_text_y: :none,
    legend_position: :right,
    legend_box_spacing: -72,
    plot_title: [margin: [left: 25, bottom: 5.5], size: 20],
    plot_margin: [top: 7, right: 17.5, bottom: 17, left: 5.5]
  )

## After: the key as a drawing of its own

grid =
  bars.()
  |> Plot.facet_grid(rows: {:reorder, [:place, :row_order]}, switch: :y)
  |> Plot.scale_fill_manual(values: status_colors, breaks: status_order)
  |> Plot.scale_x_continuous(breaks: decade_breaks, labels: decade_labels)
  |> Plot.coord_cartesian(expand: [bottom: false])
  |> Plot.labs(x: :none, y: :none, fill: :none)
  |> Plot.theme_minimal(theme_options)
  |> Plot.theme(
    strip_text_y_left: [angle: 0, hjust: 1, vjust: 0.5, size: 18],
    strip_placement: :outside,
    panel_spacing_y: {8, :pt},
    panel_grid: :none,
    axis_text_x: [size: 10],
    axis_text_y: :none
  )

# The key, in units of its own: two boxes a bar wide, one above the other.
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
  |> Plot.annotate(:text,
    x: 4,
    y: 34,
    label: "decade\ntotal",
    color: cream,
    size: 2.4,
    lineheight: 0.9
  )
  |> Plot.scale_x_continuous(limits: {0, 40}, expand: [mult: 0, add: 0])
  |> Plot.scale_y_continuous(limits: {0, 220}, expand: [mult: 0, add: 0])
  |> Plot.theme_void(theme_options)

key_size = [width: 200, height: 96]
# The key's glyphs and clip paths get ids of their own: the grid defines the same Fira Sans glyphs
# under the same ids, and a page may hold each id once.
key_svg =
  key
  |> Giggly.to_svg(key_size)
  |> IO.iodata_to_binary()
  |> String.replace(["id='", "href='#", "url(#"], &(&1 <> "key-"))

figure =
  [
    grid: grid,
    legends: [justification: {0, 0.5}],
    key:
      {key_svg,
       width: {key_size[:width] * 0.75, :pt},
       height: {key_size[:height] * 0.75, :pt},
       justification: {0, 0.5}}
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

size = [width: 860, height: 1150]

%{
  "before" => Giggly.to_svg(notebook, size),
  "after" => Giggly.to_svg(figure, size)
}
