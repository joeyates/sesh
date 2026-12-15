defmodule Sesh.MixProject do
  use Mix.Project

  @version "0.1.0"

  def project do
    [
      app: :sesh,
      version: @version,
      elixir: "~> 1.15",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description: "An Elixir ssh client, wrapping Erlang's `:ssh`",
      docs: docs(),
      package: package()
    ]
  end

  def application do
    [
      extra_applications: [:logger, :ssh]
    ]
  end

  defp deps do
    [
      {:ex_doc, ">= 0.0.0", only: :dev, runtime: false},
      {:mox, "~> 1.3.2", only: :test}
    ]
  end

  defp docs() do
    [
      source_ref: "v#{@version}",
      source_url: "https://github.com/joeyates/sesh",
      main: "readme",
      extras: ["README.md", "CHANGELOG.md"],
      groups_for_modules: [
        Core: [
          Sesh,
          Sesh.Connection,
          Sesh.ConnectionInfo,
          Sesh.Result
        ]
      ]
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_env), do: ["lib"]

  defp package do
    [
      maintainers: ["Joe Yates"],
      licenses: ["MIT"],
      links: %{"GitHub" => "https://github.com/joeyates/sesh"}
    ]
  end
end
