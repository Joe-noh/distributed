import Config

config :distributed, Distributed.Plug.Router, port: System.get_env("PORT", "4000")
