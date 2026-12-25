defmodule Echo.ServerTest do
  use ExUnit.Case

  describe "call" do
    setup do
      {:ok, pid} = Echo.Server.start_link(%{})

      %{pid: pid}
    end

    test "returns given term", %{pid: pid} do
      assert Echo.Server.call(pid, :hey) == :hey
    end
  end
end
