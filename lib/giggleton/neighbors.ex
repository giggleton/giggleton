defmodule Giggleton.Neighbors do
  @moduledoc """
  The village's neighbors: packages that work alongside the residents but haven't moved in, so
  they have no pattern or page of their own yet. Each is a box on the Residents page linking to
  its documentation.
  """

  @neighbors [
    %{
      id: "gig_ridges",
      description:
        "Ridgeline plots: each group's distribution drawn along its own baseline, the ridges " <>
          "overlapping. The first plugin, built on Giggly's layer API.",
      docs: "https://hexdocs.pm/gig_ridges"
    },
    %{
      id: "gig_repel",
      description:
        "Labels that push off each other and off the points, so you can read them. ggrepel's " <>
          "text and label geoms, for Giggly.",
      docs: "https://hexdocs.pm/gig_repel"
    },
    %{
      id: "gig_sketch",
      description:
        "Plots that look hand-drawn: wobbly bars and lines, hatched fills, and paper to put them " <>
          "on. ggsketch's geoms and themes, for Giggly.",
      docs: "https://hexdocs.pm/gig_sketch"
    },
    %{
      id: "gig_beeswarm",
      description:
        "Points set side by side where they would land on one another, so every value shows and " <>
          "the swarm shows the group's shape. ggbeeswarm's geoms, for Giggly.",
      docs: "https://hexdocs.pm/gig_beeswarm"
    },
    %{
      id: "gig_typst",
      description:
        "Typst text and maths as labels: titles, axes, legends, annotations and facet strips, " <>
          "set by Typst and drawn into the plot.",
      docs: "https://hexdocs.pm/gig_typst"
    },
    %{
      id: "gig_datasets",
      description:
        "ggplot2's example datasets, and R's, as plain columns that Giggly, Explorer and Kino " <>
          "all read.",
      docs: "https://hexdocs.pm/gig_datasets"
    },
    %{
      id: "kino_giggly",
      description:
        "Draws Giggly plots in Livebook. Leave a plot as a cell's last value and it draws itself.",
      docs: "https://hexdocs.pm/kino_giggly"
    }
  ]

  @doc "Every neighbor, in the order the Residents page lists them."
  def all_neighbors, do: @neighbors
end
