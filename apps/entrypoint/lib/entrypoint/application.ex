defmodule Entrypoint.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    topologies = Application.get_env(:entrypoint, :cluster_topologies) || []

    children = [
      {Cluster.Supervisor, [topologies, [name: Entrypoint.ClusterSupervisor]]},
      {Horde.Registry, [name: Entrypoint.Registry, members: :auto, keys: :unique]},
      {
        Horde.DynamicSupervisor,
        [name: Entrypoint.DynamicSupervisor, members: :auto, strategy: :one_for_one]
      },
      Entrypoint.Manager
    ]

    opts = [strategy: :one_for_one, name: Entrypoint.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
