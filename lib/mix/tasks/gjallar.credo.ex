defmodule Mix.Tasks.Gjallar.Credo do
  use Mix.Task
  @shortdoc "Run Credo (with optional --strict). Honors :gjallar config and CLI flags."

  @moduledoc """
  Wrapper around `mix credo`.

  ## Options
    * `--credo-strict` : pass `--strict` to Credo
  """

  @preferred_cli_env :dev

  @impl Mix.Task
  def run(argv) do
    {opts, _rest, _invalid} = OptionParser.parse(argv, switches: [credo_strict: :boolean])
    strict? = opts[:credo_strict] || Gjallar.credo_strict?()

    if Gjallar.credo_available?() do
      args = if strict?, do: ["--strict"], else: []
      Mix.Task.rerun("credo", args)
    else
      Mix.raise(
        "Credo is not installed. Add {:credo, \"~> 1.7\", only: [:dev, :test], runtime: false}."
      )
    end
  end
end
