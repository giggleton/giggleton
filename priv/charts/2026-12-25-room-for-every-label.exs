alias Giggly.Plot

# Fig. 1 and 2: every car in mtcars by name, as geom_text/3 writes them and as gig_repel moves them.
cars =
  GigDatasets.mtcars()
  |> Plot.new(%{x: :wt, y: :mpg, label: :model})
  |> Plot.geom_point(color: "firebrick")
  |> Plot.labs(x: "Weight (1,000 lbs)", y: "Miles per gallon")

cars_size = [width: 640, height: 480]

# Fig. 3: a few mammals by name. The rest have no label, but their points still push.
famous = [
  "African elephant",
  "Asian elephant",
  "Human",
  "Chimpanzee",
  "Cow",
  "Horse",
  "Pig",
  "Dog",
  "Domestic cat",
  "House mouse",
  "Little brown bat",
  "Big brown bat",
  "Owl monkey",
  "Rabbit",
  "Red fox",
  "Lesser short-tailed shrew"
]

msleep = GigDatasets.msleep()

# Mammals whose brain nobody weighed have no place on the plot.
weighed =
  [msleep[:name], msleep[:bodywt], msleep[:brainwt]]
  |> Enum.zip()
  |> Enum.filter(fn {_name, _bodywt, brainwt} -> brainwt end)
  |> Enum.map(fn {name, bodywt, brainwt} ->
    %{bodywt: bodywt, brainwt: brainwt, name: if(name in famous, do: name)}
  end)

mammals =
  weighed
  |> Plot.new(%{x: :bodywt, y: :brainwt, label: :name})
  |> Plot.geom_point(color: "#666666")
  |> GigRepel.geom_text_repel(min_segment_length: 0, segment_color: "#999999", size: 3.4)
  |> Plot.scale_x_log10()
  |> Plot.scale_y_log10()
  |> Plot.labs(x: "Body weight (kg), log scale", y: "Brain weight (kg), log scale")

# Fig. 4: names at the ends of lines, moving only up and down. A year's price is the average of its
# months' medians; 2015 is left out, as its data stops in July.
cities = ["Austin", "Collin County", "Dallas", "Fort Worth", "Houston", "San Antonio", "El Paso"]
txhousing = GigDatasets.txhousing()

yearly =
  [txhousing[:city], txhousing[:year], txhousing[:median]]
  |> Enum.zip()
  |> Enum.filter(fn {city, year, median} -> city in cities and year < 2015 and median end)
  |> Enum.group_by(fn {city, year, _median} -> {city, year} end, &elem(&1, 2))
  |> Enum.sort()
  |> Enum.map(fn {{city, year}, medians} ->
    %{
      city: city,
      year: year,
      price: Enum.sum(medians) / length(medians) / 1000,
      name: if(year == 2014, do: city)
    }
  end)

prices =
  yearly
  |> Plot.new(%{x: :year, y: :price, color: :city, label: :name})
  |> Plot.geom_line(linewidth: 0.8)
  |> GigRepel.geom_text_repel(
    direction: :y,
    nudge_x: 0.6,
    hjust: 0,
    xlim: {2014.3, :none},
    segment_color: "#BBBBBB"
  )
  |> Plot.scale_x_continuous(limits: {2000, 2018}, breaks: [2000, 2005, 2010, 2014])
  |> Plot.guides(color: :none)
  |> Plot.labs(x: :none, y: "Median sale price ($1,000s)")
  |> Plot.theme_minimal()

%{
  "text" => cars |> Plot.geom_text() |> Giggly.to_svg(cars_size),
  "repel" => cars |> GigRepel.geom_text_repel() |> Giggly.to_svg(cars_size),
  "mammals" => Giggly.to_svg(mammals, width: 640, height: 440),
  "prices" => Giggly.to_svg(prices, width: 640, height: 400)
}
