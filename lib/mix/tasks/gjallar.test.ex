defmodule Mix.Tasks.Gjallar.Test do
  use Mix.Task
  @shortdoc "Run tests with coverage and enforce minimum coverage (excoveralls if present)"

  @impl Mix.Task
  def run(argv) do
    {cli, test_args} =
      case Enum.split_while(argv, &(&1 != "--")) do
        {ours, rest} -> {parse_cli(ours), Enum.drop(rest, 1)}
      end

    min = Gjallar.min_coverage(cli)

    if Gjallar.excoveralls_available?() do
      Mix.Task.rerun("coveralls", ["--min-coverage", Integer.to_string(min) | test_args])
    else
      Mix.Task.rerun("test", ["--cover" | test_args])
      Gjallar.enforce_coverage_fallback!(min)
    end
  end

  defp parse_cli(args) do
    {opts, _rest, _invalid} = OptionParser.parse(args, switches: [min_coverage: :integer])
    Map.new(opts)
  end
end
