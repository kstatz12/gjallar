defmodule GjallarTest do
  use ExUnit.Case
  doctest Gjallar

  test "greets the world" do
    assert Gjallar.hello() == :world
  end
end
