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

  get "/tasks" do
    {:ok, tasks} = Database.Task.list()

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, task_list(tasks))
  end

  post "/tasks" do
    %{"title" => title} = conn.params

    {:ok, tasks} = Database.Task.create(title)

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, task_list(tasks))
  end

  post "/tasks/:id/toggle" do
    %{"id" => id} = conn.path_params
    {id, _} = Integer.parse(id)

    {:ok, tasks} = Database.Task.toggle(id)

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, task_list(tasks))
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

  defp task_list(tasks) do
    list =
      Enum.map(tasks, fn task ->
        ~s"""
        <li data-on:click="@post('/tasks/#{task.id}/toggle')">
          #{if task.done, do: "<s>#{task.title}</s>", else: task.title}
        </li>
        """
      end)

    ~s[<ul id="task-list">#{list}</ul>]
  end
end
