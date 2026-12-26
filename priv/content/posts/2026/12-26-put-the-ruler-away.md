%{
  title: "Put the ruler away",
  description: "gig_sketch is ggsketch for Giggly: bars, lines and even the grid, drawn as if by hand.",
  residents: [:giggly],
  tags: ["themes", "plugins", "packages"]
}
---
There's no big reason for this one. I saw [ggsketch](https://github.com/orijitghosh/ggsketch), Arijit Ghosh's ggplot2 extension that makes plots look hand-drawn, and thought it looked fun.

And lo, 42 of Giggly's 49 geoms now have a sketched twin. Put `sketch` in the name and carry on as usual:

```elixir
alias Giggly.Plot

classes =
  GigDatasets.mpg()
  |> Plot.new(%{x: :class, fill: :drv})
  |> GigSketch.geom_sketch_bar()

classes
```

![Fig. 1 — Cars by class and drive, drawn by someone in a hurry.](/charts/2026-12-26-put-the-ruler-away/bars.svg)

It's still a bar chart: the counting, stacking and legend are all Giggly's. Only the drawing has changed. `roughness:` sets how unsteady the hand is, and `fill_style:` how it colors things in (hatching, cross-hatching, scribbles, dots, watercolor and more).

The bars look a bit odd against that perfectly straight grid, though. That's what the theme is for:

```elixir
classes |> GigSketch.theme_sketch(rough_frame: true)
```

![Fig. 2 — The same bars, with a grid, border and ticks to match.](/charts/2026-12-26-put-the-ruler-away/sketched.svg)

`theme_sketch` puts the plot on cream paper, and `rough_frame: true` sketches the grid lines, border and ticks. You can also replace or style individual elements:

```elixir
classes
|> Plot.theme(panel_grid_major: GigSketch.element_sketch_line())
```

*[Note - as before, I've left the axis titles out of the code.]*

## A few more

Here are some of the other geoms, with a few different fills:

![Fig. 3 — Box plots, violins, a scribbled histogram, a watercolor area, contours, ellipses around groups of points, and, of course, North Carolina.](/charts/2026-12-26-put-the-ruler-away/geoms.svg)

And here are some of the papers. The first four are from `sketch_style`, which picks the paper, ink and colors together. The last two are `theme_sketch` with a `paper:`.

![Fig. 4 — Notebook, chalkboard, blueprint, field notes, aged and graph paper.](/charts/2026-12-26-put-the-ruler-away/papers.svg)

## Redrawing what's already there

[For gig_repel](/posts/room-for-every-label), Giggly had to allow a plugin to finish its drawing once the size of the panel is known. gig_sketch needs that too. A wobble is measured in points, so that a line strays just as far on a big chart as on a small one. The scope of what gig_sketch needs is more broad.

**The geoms.** A sketched bar should be a regular bar right up until it's drawn. I didn't want gig_sketch to have its own copy of how bars get counted, stacked and sized. So Giggly now has *styles*. Giggly works out its marks as it always has, and then, instead of drawing them, hands them to the plugin as simple shapes: lines, rectangles, polygons and circles, each in its final place. The plugin hands back whatever should be drawn instead. For gig_sketch, a rectangle goes in, and some wobbly strokes and hatching come out. That's also why there are so many sketched geoms: once one worked, most of the others only had to say which Giggly geom they were a sketch of.

**The theme.** Grid lines, ticks and borders don't belong to any geom. They come from the theme, and a plugin had no way to get at them. Now any line or rectangle in a theme can be given a style, and it gets the same treatment: Giggly works out where it goes, and the plugin draws it. The bars and the grid behind them are drawn by the same code.

There were some smaller changes too. Plugins could already build on some of Giggly's geoms, but bars and lines weren't on the list. `position: :dodge` didn't know that a plugin's bars have a width. And a plugin can now have aesthetics of its own, with scales and legends, so you can map `roughness` to a column.

Text is left as it is. If you want handwriting, give `theme_sketch` a handwriting font as its `base_family:`.

## Close to ggsketch, not a copy

ggsketch is MIT-licensed, but gig_sketch still isn't a port. Claude built the sketching from the methods ggsketch cites, and measured ggsketch's drawings to get the wobble about right. The colors and papers are ggsketch's own.

The wobble is random, so it won't match ggsketch stroke for stroke. It does match itself: the same `seed:` always draws the same plot, and it's 1 unless you change it.

ggsketch also has some chart types that ggplot2 doesn't, like pies and radar charts. Those aren't in gig_sketch yet.

## Try it

```elixir
Mix.install([
  {:giggly, "~> 0.5.0"},
  {:gig_sketch, "~> 0.1.0"},
  {:kino_giggly, "~> 0.4.0"},
  {:gig_datasets, "~> 0.2.0"}
])
```

Add `{:gig_repel, "~> 0.1.1"}` as well and you get sketched labels that keep out of each other's way.

gig_sketch is on [Hex](https://hex.pm/packages/gig_sketch), with its documentation at [hexdocs](https://hexdocs.pm/gig_sketch).
