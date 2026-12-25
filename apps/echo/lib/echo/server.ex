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

  def child_spec(opts) do
    %{start: {__MODULE__, :start_link, [opts]}}
  end

  def start_link(opts) do
    GenServer.start_link(__MODULE__, %{}, name: Map.get(opts, :name))
  end

  def call(pid, term) do
    GenServer.call(pid, term)
  end
end
