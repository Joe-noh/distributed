defmodule Distributed.Plug.Router do
  use Plug.Router

  plug :match
  plug :dispatch

  post "/echo" do
    with %{"input" => input} <- conn.params,
         response = Echo.Server.call(Distributed.Manager.via(:echo), input) do
      conn
      |> put_resp_content_type("text/html")
      |> send_resp(200, ~s(<pre id="echo-response">&gt; #{response}</pre>))
    else
      _ -> send_resp(conn, 404, "Not Found")
    end
  end

  match _ do
    index_html = Path.join(:code.priv_dir(:distributed), "static/index.html")

    if File.exists?(index_html) do
      conn
      |> put_resp_content_type("text/html")
      |> send_file(200, index_html)
    else
      send_resp(conn, 404, "Not Found")
    end
  end
end
