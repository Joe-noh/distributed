import Config

config :distributed,
  cluster_topologies: [
    local_epmd: [
      strategy: Cluster.Strategy.LocalEpmd
    ]
  ]

config :mnesia,
  dir: ~c'.mnesia/#{Mix.env()}/#{node()}'
