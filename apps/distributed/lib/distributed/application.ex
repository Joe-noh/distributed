defmodule Distributed.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    topologies = Application.get_env(:distributed, :cluster_topologies) || []
    router_opts = Application.get_env(:distributed, Distributed.Plug.Router)

    children = [
      {Cluster.Supervisor, [topologies, [name: Distributed.ClusterSupervisor]]},
      {Horde.Registry, [name: Distributed.Registry, members: :auto, keys: :unique]},
      {
        Horde.DynamicSupervisor,
        [name: Distributed.DynamicSupervisor, members: :auto, strategy: :one_for_one]
      },
      {Bandit, Keyword.merge([plug: Distributed.Plug.Endpoint], router_opts)},
      Distributed.Manager
    ]

    opts = [strategy: :one_for_one, name: Distributed.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
