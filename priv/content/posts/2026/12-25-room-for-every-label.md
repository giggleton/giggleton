%{
  title: "Room for every label",
  description: "gig_repel is ggrepel for Giggly: labels that push off each other and off the points, so you can read them all.",
  residents: [:giggly],
  tags: ["labels", "plugins", "packages"]
}
---
Kamil Slowikowski's [ggrepel](https://ggrepel.slowkow.com/) is one of the most used ggplot2 extensions, and anyone coming to Giggly from R is going to look for it.

Enter gig_repel.

ggrepel is popular because it fixes a common problem. You make a scatterplot and it seems like a good idea to label the points:

```elixir
alias Giggly.Plot

cars =
  GigDatasets.mtcars()
  |> Plot.new(%{x: :wt, y: :mpg, label: :model})
  |> Plot.geom_point(color: "firebrick")

cars |> Plot.geom_text()
```

![Fig. 1 — Every car in mtcars. Mercedes are a maintenance nightmare for visualization as well, I guess.](/charts/2026-12-25-room-for-every-label/text.svg)

Yikes - need more scatter for this plot. No problem - swap in gig_repel:

```elixir
cars |> GigRepel.geom_text_repel()
```

![Fig. 2 — The same cars, with labels that keep out of each other's way.](/charts/2026-12-25-room-for-every-label/repel.svg)

The labels, uh, repel each other and the points, and stay inside the panel. A label that ends up far enough from its point draws a line to it.

Labels proper (i.e., boxed text that `geom_label` draws) work too - `geom_label_repel/3` does the same thing for `geom_label/3`.

Notably I learned that this process isn't omnipotent. A label that starts out on top of more than ten other labels and points is left out by default (this is what ggrepel does). `max_overlaps: :infinity` keeps them all.

*[Note - for clarity, I've left the axis titles and themes out of the code here and below.]*

## Name only the interesting ones

To just show some labels, give a row a label of `nil` and it isn't named, but its point is still drawn. Here are the mammals from [Scales are the hard part](/posts/weights-and-measures) again, with a few familiar ones named. `mammals` leaves out the species with no brain weight, and `name` is `nil` for all but the familiar ones:

```elixir
mammals
|> Plot.new(%{x: :bodywt, y: :brainwt, label: :name})
|> Plot.geom_point(color: "#666666")
|> GigRepel.geom_text_repel(
  min_segment_length: 0,
  segment_color: "#999999",
  size: 3.4
)
|> Plot.scale_x_log10()
|> Plot.scale_y_log10()
```

`min_segment_length: 0` draws every line, however short, which helps when most points aren't labeled.

![Fig. 3 — Body and brain weights of mammals.](/charts/2026-12-25-room-for-every-label/mammals.svg)

## Skip the legend

Another interesting use case is replacing legends entirely with text geoms. With a line color for each city and more than a few levels, it's easier to see the relationship with a label. gig_repel can be set to avoid collisions, but only move those labels vertically:

```elixir
prices
|> Plot.new(%{x: :year, y: :price, color: :city, label: :name})
|> Plot.geom_line(linewidth: 0.8)
|> GigRepel.geom_text_repel(
  direction: :y,
  nudge_x: 0.6,
  hjust: 0,
  xlim: {2014.3, :none},
  segment_color: "#BBBBBB"
)
|> Plot.scale_x_continuous(limits: {2000, 2018})
|> Plot.guides(color: :none)
```

`name` is the city in 2014 and `nil` in every other year. `nudge_x:` starts each name to the right of its line, `xlim:` keeps it there, and the x axis runs on to 2018 to make room.

![Fig. 4 — Median home prices in seven Texas housing markets, averaged over each year.](/charts/2026-12-25-room-for-every-label/prices.svg)

## It has to know how big the paper is

gig_repel was not the first plugin I wrote, or even the second (or third). Before 0.5, Giggly did not expose the positions of plot elements after the layout of the plot had been completed; it only allowed plugins to draw geoms to be laid out by the engine using their mapped data. To move text and labels around to avoid collisions, you need to know how wide the panel is, and the panel gets whatever is left once the axes, titles and legend have taken their share.

In Giggly 0.5 a plugin can hand over a drawing that isn't finished, and Giggly asks for the rest once it knows the panel's size. Draw the same plot bigger and the labels are laid out again for the new size.

The layout process itself is a lot of small pushes. In each round, every label is pushed away from whatever it overlaps and pulled back toward where it started, until nothing moves. Whatever still overlaps gets a second pass with no pull, and anything stuck gets a kick.

## Close to ggrepel, not a copy

A lot of what makes Giggleton a good project for AI is tied to the existence of good examples - Claude can read the R code to figure out what it is supposed to do and test that against examples. ggrepel is GPL, and I did not want gig_repel to be GPL, so in this case Claude was expressly barred from using or even reading ggrepel's code and instead worked out gig_repel's logic by looking at example drawings and documentation.

That means the output won't match what otherwise seems like an identical set of commands in ggplot2. Even if we had just ported the code, ggrepel's own labels move from run to run unless you set a seed, so there isn't one right answer to match anyway. Instead, the tests lay out `mtcars` from five seeds and check what matters: all 32 names are there, none of them overlap, no point touches a label, and the names sit roughly as far from their points as ggrepel's appear to.

We did change one thing on purpose. gig_repel's seed is 0 unless you change it, so the same plot always comes out the same way.

Two things aren't in gig_repel yet: curved lines, and keeping off points mapped to a size scale.

## Try it

```elixir
Mix.install([
  {:giggly, "~> 0.5.0"},
  {:gig_repel, "~> 0.1.1"},
  {:kino_giggly, "~> 0.4.0"},
  {:gig_datasets, "~> 0.2.0"}
])
```

gig_repel is on [Hex](https://hex.pm/packages/gig_repel), with its documentation at [hexdocs](https://hexdocs.pm/gig_repel).
