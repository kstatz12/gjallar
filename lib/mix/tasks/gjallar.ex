defmodule Mix.Tasks.Gjallar do
  use Mix.Task

  @shortdoc "Run full CI pipeline: deps, compile, format, test + coverage"
  @moduledoc """
  Runs the full pipeline in one command:

    * `mix deps.get`
    * `mix deps.compile`
    * `mix format` (write or check, configurable)
    * `mix coveralls --min-coverage N` if available
      or `mix test --cover` with fallback coverage gate

  ## Options

    * `--min-coverage N` : integer percentage threshold (overrides config)
    * `--format write`   : auto-format (default :check)
    * `--format check`   : check formatting only
    * `--pass-exit-status`: pass to `mix format --check-formatted`
    * `--` + args        : forwarded to tests
  """

  @preferred_cli_env :test

  @impl Mix.Task
  def run(argv) do
    {cli, test_args} = split_args(argv)
    min = Gjallar.min_coverage(cli)
    format_mode = Gjallar.format_mode(cli)
    credo_mode = Gjallar.credo_mode(cli)
    credo_strict = Gjallar.credo_strict?(cli)

    Mix.Task.run("deps.get")
    Mix.Task.run("deps.compile")

    run_format(format_mode, cli)

    run_credo(credo_mode, credo_strict)

    if Gjallar.excoveralls_available?() do
      args = ["--min-coverage", Integer.to_string(min)] ++ test_args
      Mix.Task.rerun("coveralls", args)
    else
      Mix.Task.rerun("test", ["--cover" | test_args])
      Gjallar.enforce_coverage_fallback!(min)
    end
  end

  defp split_args(argv) do
    {ours, rest} = Enum.split_while(argv, &(&1 != "--"))
    {parse_cli(ours), Enum.drop(rest, 1)}
  end

  defp parse_cli(args) do
    {opts, _rest, _invalid} =
      OptionParser.parse(
        args,
        switches: [
          min_coverage: :integer,
          format: :string,
          pass_exit_status: :boolean
        ]
      )

    Map.new(opts)
  end

  defp run_format(:write, _cli), do: Mix.Task.run("format")

  defp run_format(:check, cli) do
    args =
      if cli[:pass_exit_status],
        do: ["--check-formatted", "--pass-exit-status"],
        else: ["--check-formatted"]

    Mix.Task.run("format", args)
  end

  defp run_credo(:off, _strict), do: :ok

  defp run_credo(mode, strict?) when mode in [:optional, :require] do
    if Gjallar.credo_available?() do
      args = if strict?, do: ["--strict"], else: []
      Mix.Task.rerun("credo", args)
    else
      case mode do
        :optional ->
          Mix.shell().info("Credo not installed; skipping (set --credo require to enforce).")
          :ok

        :require ->
          Mix.raise("Credo is required but not available. Add {:credo, ...} to deps.")
      end
    end
  end
end
