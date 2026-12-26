defmodule Distributed.Plug.Endpoint do
  use Plug.Builder

  plug Plug.Parsers,
    parsers: [:urlencoded, :json],
    json_decoder: JSON

  plug Plug.Static,
    at: "/",
    from: {:distributed, "priv/static"},
    gzip: false

  plug Distributed.Plug.Router
end
