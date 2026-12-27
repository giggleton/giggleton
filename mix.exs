defmodule Giggleton.MixProject do
  use Mix.Project

  def project do
    [
      app: :giggleton,
      version: "0.1.0",
      elixir: "~> 1.17",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      compilers: [:phoenix_live_view] ++ Mix.compilers(),
      listeners: [Phoenix.CodeReloader]
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {Giggleton.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  def cli do
    [
      preferred_envs: [precommit: :test]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      {:phoenix, "~> 1.8.15"},
      {:phoenix_html, "~> 4.1"},
      {:phoenix_live_reload, "~> 1.2", only: :dev},
      {:phoenix_live_view, "~> 1.2.0"},
      {:lazy_html, ">= 0.1.0", only: :test},
      {:esbuild, "~> 0.10", runtime: Mix.env() == :dev},
      {:tailwind, "~> 0.5", runtime: Mix.env() == :dev},
      {:heroicons,
       github: "tailwindlabs/heroicons",
       tag: "v2.2.0",
       sparse: "optimized",
       app: false,
       compile: false,
       depth: 1},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:jason, "~> 1.2"},
      {:dns_cluster, "~> 0.2.0"},
      {:bandit, "~> 1.5"},
      {:nimble_publisher, "~> 2.2"},
      # Parses posts with the extensions they use, such as footnotes; see Giggleton.Markdown.
      {:mdex, "~> 0.15"},
      {:makeup_elixir, ">= 0.0.0"},
      {:giggly, "~> 0.5.0"},
      # ggplot2's example datasets, which Giggly 0.2 moved to a package of their own.
      {:gig_datasets, "~> 0.2.0"},
      # Optional in Giggly; listed so charts can measure and draw text in the fonts Pica holds.
      {:pica, "~> 0.1"},
      # Optional in Giggly; listed so maps can be drawn in projections other than longitude and latitude.
      {:loxo, "~> 0.1"},
      # Ridgeline plots for Giggly, after R's ggridges.
      {:gig_ridges, "~> 0.1.1"},
      # Labels that push apart, after R's ggrepel.
      {:gig_repel, "~> 0.1.1"},
      # Hand-drawn layers and themes, after R's ggsketch.
      {:gig_sketch, "~> 0.1.0"},
      # Beeswarm and quasirandom point layers, after R's ggbeeswarm.
      {:gig_beeswarm, "~> 0.1.0"}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to install project dependencies and perform other setup tasks, run:
  #
  #     $ mix setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get", "assets.setup", "assets.build"],
      "assets.setup": ["tailwind.install --if-missing", "esbuild.install --if-missing"],
      "assets.build": ["compile", "tailwind giggleton", "esbuild giggleton"],
      "assets.deploy": [
        "tailwind giggleton --minify",
        "esbuild giggleton --minify",
        "phx.digest"
      ],
      precommit: ["compile --warnings-as-errors", "deps.unlock --unused", "format", "test"]
    ]
  end
end
