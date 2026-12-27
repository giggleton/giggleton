%{
  title: "Points side by side",
  description: "gig_beeswarm is ggbeeswarm for Giggly: points set side by side where they would pile up, so every value shows and the swarm shows the shape.",
  residents: [:giggly],
  tags: ["distributions", "plugins", "packages"]
}
---
I built `gig_beeswarm` mostly because [ggbeeswarm](https://github.com/eclarke/ggbeeswarm), Erik Clarke and Scott Sherrill-Mix's ggplot2 extension, is popular in R. Going in, I wasn't really sure what people used it for.

Claude pointed me to a dataset describing eruptions at Old Faithful. Here are 272 eruptions from `GigDatasets.faithful/0`, drawn two ways:

```elixir
alias Giggly.Plot

minutes = GigDatasets.faithful()[:eruptions]

geyser =
  [geyser: List.duplicate("Old Faithful", length(minutes)), minutes: minutes]
  |> Plot.new(%{x: :geyser, y: :minutes})

geyser |> Plot.geom_boxplot()
geyser |> GigBeeswarm.geom_beeswarm()
```

![Fig. 1 — Old Faithful's 272 eruptions as a boxplot.](/charts/2026-12-27-points-side-by-side/faithful-box.svg)
![Fig. 2 — The same 272 eruptions, packed side by side.](/charts/2026-12-27-points-side-by-side/faithful-swarm.svg)

The box runs from about 2.2 to 4.5 minutes with the median at 4, which looks like one ordinary, lopsided group. The beeswarm shows two: short eruptions around two minutes, and long ones around four and a half. Right in the middle of that box, strictly between 2.5 and 3.5 minutes, only 12 of the 272 eruptions land.

Cool - I get why you would use this. I love boxplots so I hope this doesn't mean I don't want to use them again.

*[Note - as before, I've left the axis titles out of the code here and below.]*

## Why points and jitter don't cut it

That's the dramatic case, anyway. The underlying point is just that, when you plot a number against a category, the usual options each lose something.

Plain points land on top of one another. Here is `mpg`, highway mileage by vehicle class:

```elixir
classes =
  GigDatasets.mpg()
  |> Plot.new(%{x: :class, y: :hwy})

classes |> Plot.geom_point()
```

![Fig. 3 — 234 cars collapsed onto 70 spots. One SUV dot is 19 cars.](/charts/2026-12-27-points-side-by-side/mpg-point.svg)

There are 234 cars in that chart, sitting on 70 spots. One of the SUV dots at 17 mpg is hiding 19 cars. You can add `geom_jitter` to pull them apart, which helps a bit, except the sideways spread is random noise and points still land on top of each other. Boxplots and violins show the shape cleanly, but you lose the actual observations and can't tell how few cars might be behind a wide curve.

Swap in `gig_beeswarm`:

```elixir
classes |> GigBeeswarm.geom_quasirandom()
```

![Fig. 4 — All 234 cars, spread sideways by how many share a mileage.](/charts/2026-12-27-points-side-by-side/mpg-quasirandom.svg)

Every car stays at its exact mileage, and the width of each column shows where they pile up. A violin's shape, made out of the data.

## Quasirandom or beeswarm?

`gig_beeswarm` has two geoms, and the names leave a lot to be desired.

`geom_quasirandom/3` spreads points evenly within the local density of their group. It's the one to try first: it stays inside its `width:`, works fine on larger groups, and uses a deterministic sequence so the same plot draws the same way every time. It's also built as a Giggly position (`GigBeeswarm.Quasirandom`), which means another layer can move by the exact same offsets. Put `geom_text/3` on top with `position: GigBeeswarm.Quasirandom` and each label follows its point instead of sitting back on the center line:

```elixir
classes
|> Plot.geom_violin(fill: "grey", alpha: 0.35)
|> GigBeeswarm.geom_quasirandom()
|> Plot.geom_text(%{label: :model}, position: GigBeeswarm.Quasirandom, hjust: -0.2)
```

`geom_beeswarm/3` packs points side by side so they touch without overlapping. It's better for small to medium groups where every dot matters, like Old Faithful above. The catch is that a swarm is as wide as its points need. Given a big group with lots of ties, like front-wheel and four-wheel drive in `mpg` (over 100 cars each), the swarms run straight into their neighbors and off the edge of the panel:

```elixir
drives =
  GigDatasets.mpg()
  |> Plot.new(%{x: :drv, y: :hwy})

drives |> GigBeeswarm.geom_beeswarm(size: 2)
drives |> GigBeeswarm.geom_beeswarm(size: 2, corral: :gutter)
```

![Fig. 5 — Too many dots for the lane: four-wheel and front-wheel drive run into each other.](/charts/2026-12-27-points-side-by-side/drv-crowded.svg)
![Fig. 6 — corral: :gutter gathers the strays along the edge of their lane.](/charts/2026-12-27-points-side-by-side/drv-corral.svg)

You can shrink `size:`, switch to `method: :compact_swarm`, or corral stray points with `corral:` (`:gutter`, `:wrap`, `:random`, or `:omit`). Once groups get big, though, `geom_quasirandom/3` is usually the better call.

There's a lot more available - smiley and frowney bands, Tukey textured strips, hex and square grids, `priority:`, `side:`, and `varwidth:`. The [Livebook notebook](https://github.com/giggleton/gig_beeswarm/blob/main/notebooks/gig_beeswarm.livemd) shows all of them.

## Differences remain

Unlike `gig_repel`, the non-random layouts have one right answer, so they can be matched: every deterministic `geom_quasirandom/3` method places each point where `ggbeeswarm` 0.7.3 does, to within round-off. Two small differences are on purpose. `varwidth: true` narrows smaller groups by the square root of their size over the largest group's, as `ggbeeswarm`'s manual says it should (in 0.7.3, the argument does nothing). And the random methods (`:pseudorandom`, `:tukey`, `:tukey_dense`) default to `seed: 0`, so a plot comes out the same way every time.

## Try it

```elixir
Mix.install([
  {:giggly, "~> 0.5.0"},
  {:gig_beeswarm, "~> 0.1.0"},
  {:kino_giggly, "~> 0.4.0"},
  {:gig_datasets, "~> 0.2.0"}
])
```

`gig_beeswarm` is on [Hex](https://hex.pm/packages/gig_beeswarm), with its documentation at [hexdocs](https://hexdocs.pm/gig_beeswarm) and more examples in the [Livebook notebook](https://github.com/giggleton/gig_beeswarm/blob/main/notebooks/gig_beeswarm.livemd).
