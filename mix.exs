defmodule Gjallar.MixProject do
  use Mix.Project

  def project do
    [
      app: :gjallar,
      version: "0.1.0",
      elixir: "~> 1.18",
      coveralls: [mininum_coverage: 100],
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      test_coverage: [tool: ExCoveralls],
      preferred_cli_env: [
        coveralls: :test,
        "coveralls.html": :test,
        "coveralls.json": :test,
        gjallar: :test,
        "gjallar.test": :test
      ],
      description: "Opinionated CI helper: deps, compile, format, tests, coverage gate",
      package: [
        licenses: ["MIT"],
        links: %{"GitHub" => "https://github.com/kstatz12/gjallar"}
      ],
      docs: [main: "readme", extras: ["README.md"]]
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:excoveralls, "~> 0.18", only: [:dev, :test], runtime: false}
    ]
  end
end
