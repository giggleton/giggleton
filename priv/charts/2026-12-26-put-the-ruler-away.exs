alias Giggly.{Figure, Plot}

mpg = GigDatasets.mpg()
mtcars = GigDatasets.mtcars()
economics = GigDatasets.economics()

# Fig. 1 and 2: the cars in mpg by class and drive, sketched on Giggly's own theme and then on
# gig_sketch's.
classes =
  mpg
  |> Plot.new(%{x: :class, fill: :drv})
  |> GigSketch.geom_sketch_bar()
  |> Plot.labs(x: :none, y: "Cars", fill: "Drive")

bars_size = [width: 640, height: 400]

# Fig. 3: seven more geoms, each named for its function, on one theme.
small = GigSketch.theme_sketch(rough_frame: true, base_size: 9)

panel = fn plot, title ->
  plot
  |> Plot.labs(title: title, x: :none, y: :none)
  |> Plot.theme(small)
  |> Plot.theme(legend_position: :none, plot_title: [size: 10])
end

# One month a year: a watercolor's outline is redrawn for every wash, so all 574 make a huge SVG.
every_january =
  Map.new([:date, :psavert], fn column ->
    {column, economics[column] |> Enum.drop(6) |> Enum.take_every(12)}
  end)

cylinders =
  Map.update!(Map.new([:wt, :mpg, :cyl], &{&1, mtcars[&1]}), :cyl, fn cyl ->
    Enum.map(cyl, &"#{trunc(&1)}")
  end)

geoms = [
  boxplot:
    mpg
    |> Plot.new(%{x: :drv, y: :hwy, fill: :drv})
    |> GigSketch.geom_sketch_boxplot(fill_style: :hachure, hachure_gap: 1)
    |> GigSketch.scale_fill_sketch()
    |> panel.("geom_sketch_boxplot"),
  violin:
    mpg
    |> Plot.new(%{x: :drv, y: :hwy, fill: :drv})
    |> GigSketch.geom_sketch_violin(fill_style: :cross_hatch)
    |> GigSketch.scale_fill_sketch()
    |> panel.("geom_sketch_violin"),
  histogram:
    mpg
    |> Plot.new(%{x: :hwy})
    |> GigSketch.geom_sketch_histogram(binwidth: 3, fill: "#2A6F97", fill_style: :scribble)
    |> panel.("geom_sketch_histogram"),
  area:
    every_january
    |> Plot.new(%{x: :date, y: :psavert})
    |> GigSketch.geom_sketch_area(fill: "#4B8B5A", fill_style: :watercolor)
    |> panel.("geom_sketch_area"),
  contours:
    GigDatasets.faithfuld()
    |> Plot.new(%{x: :waiting, y: :eruptions, z: :density})
    |> GigSketch.geom_sketch_contour_filled(bins: 5, fill_style: :hachure, hachure_gap: 0.9)
    |> panel.("geom_sketch_contour_filled"),
  ellipses:
    cylinders
    |> Plot.new(%{x: :wt, y: :mpg, color: :cyl})
    |> GigSketch.geom_sketch_mark_ellipse()
    |> GigSketch.geom_sketch_point(size: 2)
    |> GigSketch.scale_color_sketch()
    |> panel.("geom_sketch_mark_ellipse"),
  map:
    GigDatasets.nc()
    |> Plot.new()
    |> GigSketch.geom_sketch_sf(%{fill: :BIR74}, linewidth: 0.25, hachure_gap: 0.6)
    |> GigSketch.scale_fill_sketch_c()
    |> panel.("geom_sketch_sf")
]

areas = [
  [:boxplot, :violin, :histogram],
  [:area, :contours, :ellipses],
  [:map, :map, :map]
]

# Fig. 4: six papers.
on_paper = fn plot, title ->
  plot
  |> Plot.labs(title: title, x: :none, y: :none)
  |> Plot.theme(legend_position: :none, plot_title: [size: 11])
end

papers = [
  economics
  |> Plot.new(%{x: :date, y: :unemploy})
  |> GigSketch.geom_sketch_line(medium: :ballpoint)
  |> GigSketch.sketch_style(:notebook, base_size: 10)
  |> on_paper.("notebook"),
  mpg
  |> Plot.new(%{x: :drv, fill: :drv})
  |> GigSketch.geom_sketch_bar(fill_style: :cross_hatch)
  |> GigSketch.sketch_style(:chalkboard, base_size: 10, rough_frame: true)
  |> on_paper.("chalkboard"),
  Plot.new()
  |> GigSketch.geom_sketch_function(fun: &:math.sin/1, xlim: {0, 4 * :math.pi()})
  |> GigSketch.sketch_style(:blueprint, base_size: 10)
  |> on_paper.("blueprint"),
  mpg
  |> Plot.new(%{x: :drv, y: :hwy, color: :drv})
  |> GigSketch.geom_sketch_boxplot()
  |> GigSketch.sketch_style(:field_notes, base_size: 10)
  |> on_paper.("field_notes"),
  mtcars
  |> Plot.new(%{x: :wt, y: :mpg})
  |> GigSketch.geom_sketch_point(size: 2.5)
  |> GigSketch.theme_sketch(paper: :aged, base_size: 10)
  |> on_paper.("aged"),
  mpg
  |> Plot.new(%{x: :hwy})
  |> GigSketch.geom_sketch_freqpoly(binwidth: 3)
  |> GigSketch.theme_sketch(paper: :graph, base_size: 10)
  |> on_paper.("graph")
]

%{
  "bars" => Giggly.to_svg(classes, bars_size),
  "sketched" => classes |> GigSketch.theme_sketch(rough_frame: true) |> Giggly.to_svg(bars_size),
  "geoms" =>
    geoms
    |> Figure.arrange(areas: areas)
    |> Figure.theme(small)
    |> Giggly.to_svg(width: 760, height: 720),
  "papers" => papers |> Figure.arrange(columns: 3) |> Giggly.to_svg(width: 760, height: 480)
}
