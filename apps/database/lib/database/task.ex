defmodule Database.Task do
  use Memento.Table,
    attributes: [:id, :title, :done],
    index: [:done],
    type: :ordered_set,
    autoincrement: true

  def list() do
    Memento.transaction(fn ->
      Memento.Query.all(__MODULE__)
    end)
  end

  def create(title) do
    Memento.transaction(fn ->
      Memento.Query.write(%__MODULE__{title: title, done: false})
      Memento.Query.all(__MODULE__)
    end)
  end

  def toggle(id) do
    Memento.transaction(fn ->
      task = Memento.Query.read(__MODULE__, id)

      Memento.Query.write(Map.put(task, :done, !task.done))
      Memento.Query.all(__MODULE__)
    end)
  end
end
