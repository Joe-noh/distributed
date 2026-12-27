defmodule Database.Server do
  use GenServer

  @tables [Database.Task]

  @impl true
  def init(_) do
    :net_kernel.monitor_nodes(true)

    {:ok, %{initialized: false}, {:continue, :setup}}
  end

  @impl true
  def handle_continue(:setup, state) do
    case Node.list() do
      [] -> create_tables()
      [node | _] -> join_cluster(node)
    end

    {:noreply, %{state | initialized: true}}
  end

  @impl true
  def handle_info({:nodeup, node}, %{initialized: true} = state) do
    join_cluster(node)

    {:noreply, %{state | initialized: true}}
  end

  def handle_info({:nodeup, _node}, state), do: {:noreply, state}
  def handle_info({:nodedown, _node}, state), do: {:noreply, state}

  def child_spec(opts) do
    %{start: {__MODULE__, :start_link, [opts]}}
  end

  def start_link(opts) do
    GenServer.start_link(__MODULE__, %{}, name: Map.get(opts, :name))
  end

  defp create_tables do
    Enum.each(@tables, fn table ->
      Memento.Table.create(table)
    end)
  end

  defp join_cluster(new_node) do
    Memento.start()
    Memento.add_nodes([new_node])

    Enum.each(@tables, fn table ->
      Memento.Table.set_storage_type(table, new_node, :ram_copies)
      Memento.Table.create_copy(table, new_node, :ram_copies)
    end)
  end
end
