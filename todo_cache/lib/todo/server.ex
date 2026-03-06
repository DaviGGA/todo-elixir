defmodule Todo.Server do

  def start_link(name) do
    IO.puts("Starting database server")
    GenServer.start_link(Todo.Callback, name)
  end

  def add_entry(pid, entry) do
    GenServer.cast(pid, {:add_entry, entry})
  end

  def update_entry(pid, id, update_fn) do
    GenServer.cast(pid, {:update_entry, id, update_fn})
  end

  def delete_entry(pid, id) do
    GenServer.cast(pid, {:delete_entry, id})
  end

  def entries(pid, date) do
    GenServer.call(pid, {:entries, date})
  end
end
