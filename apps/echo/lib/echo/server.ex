defmodule Echo.Server do
  @moduledoc """
  Ordinary echo server
  """

  use GenServer

  @impl true
  def init(_) do
    {:ok, %{}}
  end

  @impl true
  def handle_call(request, _, state) do
    {:reply, request, state}
  end

  def start_link(_) do
    GenServer.start_link(__MODULE__, %{})
  end

  def call(pid, term) do
    GenServer.call(pid, term)
  end
end
