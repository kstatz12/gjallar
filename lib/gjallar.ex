defmodule Gjallar do
  @moduledoc """
  Helpers for Gjallar tasks.

  ## Config (in consuming project)

      import Config
      config :gjallar,
        min_coverage: 90,           # coverage threshold for fallback gate
        format: :check,             # :check | :write
        credo: :optional,           # :off | :optional | :require
        credo_strict: false         # add --strict to credo run

  Behavior:
    * If ExCoveralls is available, use it, else fallback to :cover gate.
    * Credo run can be required/optional/off (and skipped if not installed unless required).
  """

  # --- shared config accessors ---
  def config, do: (Mix.Project.config()[:gjallar] || []) |> Map.new()

  def min_coverage(cli \\ %{}),
    do: cli[:min_coverage] || config()[:min_coverage] || 90

  def format_mode(cli \\ %{}) do
    case cli[:format] || config()[:format] || :check do
      :write -> :write
      "write" -> :write
      "check" -> :check
      _ -> :write
    end
  end

  # credo mode: :off | :optional | :require
  def credo_mode(cli \\ %{}) do
    case cli[:credo] || config()[:credo] || :optional do
      "off" -> :off
      "optional" -> :optional
      "require" -> :require
      atom when atom in [:off, :optional, :require] -> atom
      _ -> :optional
    end
  end

  def credo_strict?(cli \\ %{}),
    do: !!cli[:credo_strict] || !!config()[:credo_strict]

  # availability checks
  def excoveralls_available?,
    do:
      Code.ensure_loaded?(Mix.Tasks.Coveralls) and
        function_exported?(Mix.Tasks.Coveralls, :run, 1)

  def credo_available?,
    do: Code.ensure_loaded?(Mix.Tasks.Credo) and function_exported?(Mix.Tasks.Credo, :run, 1)

  # --- Fallback coverage gate using :cover ---
  def enforce_coverage_fallback!(min) when is_integer(min) do
    start_cover_safely()
    mods = get_cover_mods()

    if mods == [] do
      Mix.raise("Coverage check failed: no cover data (did tests run with --cover?)")
    end

    {sum, count} =
      mods
      |> Enum.map(&module_cov/1)
      |> Enum.reduce({0.0, 0}, fn c, {s, n} -> {s + c, n + 1} end)

    overall = if count == 0, do: 0.0, else: sum / count
    Mix.shell().info("Fallback coverage: #{pct(overall)} (min #{min}%)")
    if overall < min, do: Mix.raise("Coverage gate failed: #{pct(overall)} < #{min}%")
    :ok
  end

  defp get_cover_mods() do
    if Code.ensure_loaded?(:cover) and function_exported?(:cover, :modules, 0) do
      :cover.modules()
    else
      []
    end
  end

  # --- internal utils ---
  defp module_cov(mod) do
    case :cover.analyse(mod, :coverage) do
      {:ok, cov} when is_number(cov) -> cov * 100.0
      _ -> 0.0
    end
  end

  defp start_cover_safely do
    if Code.ensure_loaded?(:cover) do
      case :cover.start() do
        {:error, {:already_started, _}} -> :ok
        _ -> :ok
      end
    else
      :ok
    end
  end

  defp pct(n), do: :io_lib.format("~.1f", [n]) |> IO.iodata_to_binary()
end
