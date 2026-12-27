defmodule Distributed.Manager do
  use GenServer

  def start_link(_) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, %{}, {:continue, :spawn_apps}}
  end

  @impl true
  def handle_continue(:spawn_apps, state) do
    spawn_app(Echo.Server, :echo)
    spawn_app(Database.Server, :database)

    {:noreply, state}
  end

  def via(name) do
    {:via, Horde.Registry, {Distributed.Registry, name}}
  end

  defp spawn_app(module, name) do
    if Horde.Registry.lookup(via(name)) == [] do
      Horde.DynamicSupervisor.start_child(
        Distributed.DynamicSupervisor,
        {module, %{name: via(name)}}
      )
    end
  end
end
