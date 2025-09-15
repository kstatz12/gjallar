defmodule Mix.Tasks.Gjallar.Format do
  use Mix.Task
  @shortdoc "Run formatter in :check or :write mode"

  @impl Mix.Task
  def run(argv) do
    {opts, _rest, _invalid} =
      OptionParser.parse(argv, switches: [format: :string, pass_exit_status: :boolean])

    case opts[:format] || :check do
      "write" ->
        Mix.Task.run("format")

      :write ->
        Mix.Task.run("format")

      _ ->
        args =
          if opts[:pass_exit_status],
            do: ["--check-formatted", "--pass-exit-status"],
            else: ["--check-formatted"]

        Mix.Task.run("format", args)
    end
  end
end
