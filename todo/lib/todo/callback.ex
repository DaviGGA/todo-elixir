defmodule Todo.Callback do
  use GenServer

  def init(_arg), do: {:ok, Todo.List.new()}

  def handle_cast({:add_entry, entry}, state) do
    {:noreply, Todo.List.add_entry(state, entry)}
  end

  def handle_cast({:update_entry, id, update_fn}, state) do
    {:noreply, Todo.List.update_entry(state, id, update_fn)}
  end

  def handle_cast({:delete_entry, id}, state) do
    {:noreply, Todo.List.delete_entry(state, id)}
  end

  def handle_call({:entries, date}, _from, state) do
    {:reply, Todo.List.entries(state, date), state}
  end
end
