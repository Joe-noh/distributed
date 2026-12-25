import Config

config :entrypoint,
  cluster_topologies: [
    local_epmd: [
      strategy: Cluster.Strategy.LocalEpmd
    ]
  ]
