defmodule Entrypoint.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    topologies = Application.get_env(:entrypoint, :cluster_topologies) || []

    children = [
      {Cluster.Supervisor, [topologies, [name: Entrypoint.ClusterSupervisor]]},
      Supervisor.child_spec({Echo.Server, []}, [])
    ]

    opts = [strategy: :one_for_one, name: Entrypoint.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
