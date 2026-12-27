alias Giggly.Plot

mpg = GigDatasets.mpg()

# Fig. 1 and 2: Old Faithful's 272 eruptions as a box plot and as a beeswarm.
minutes = GigDatasets.faithful()[:eruptions]

geyser =
  [geyser: List.duplicate("Old Faithful", length(minutes)), minutes: minutes]
  |> Plot.new(%{x: :geyser, y: :minutes})
  |> Plot.labs(x: :none, y: "Eruption length (minutes)")

pair_size = [width: 360, height: 360]
wide_size = [width: 640, height: 380]

# Fig. 3 and 4: mpg highway mileage by class as plain points and with geom_quasirandom.
classes =
  mpg
  |> Plot.new(%{x: :class, y: :hwy})
  |> Plot.labs(x: :none, y: "Highway miles per gallon")

# Fig. 5 and 6: a crowded beeswarm (by drive, where two groups have over 100 cars) spilling
# into its neighbors, and pulled back in with corral: :gutter.
drives =
  mpg
  |> Plot.new(%{x: :drv, y: :hwy})
  |> Plot.labs(x: "Drive", y: "Highway miles per gallon")

%{
  "faithful-box" => geyser |> Plot.geom_boxplot() |> Giggly.to_svg(pair_size),
  "faithful-swarm" => geyser |> GigBeeswarm.geom_beeswarm() |> Giggly.to_svg(pair_size),
  "mpg-point" => classes |> Plot.geom_point() |> Giggly.to_svg(wide_size),
  "mpg-quasirandom" => classes |> GigBeeswarm.geom_quasirandom() |> Giggly.to_svg(wide_size),
  "drv-crowded" => drives |> GigBeeswarm.geom_beeswarm(size: 2) |> Giggly.to_svg(pair_size),
  "drv-corral" =>
    drives |> GigBeeswarm.geom_beeswarm(size: 2, corral: :gutter) |> Giggly.to_svg(pair_size)
}
