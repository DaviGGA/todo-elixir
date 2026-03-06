defmodule Todo.Callback do
  use GenServer

  def init(name) do
    IO.puts("Starting to-do Server.")
    {:ok, {name, nil}, {:continue, :init}}
  end

  def handle_continue(:init, {name, nil}) do
    todo_list = Todo.Database.get(name) || Todo.List.new()
    {:noreply, {name, todo_list}}
  end

  def handle_cast({:add_entry, entry}, {name, list}) do
    new_list = Todo.List.add_entry(list, entry)
    Todo.Database.store(name, new_list)
    {:noreply, {name, new_list}}
  end

  def handle_cast({:update_entry, id, update_fn}, {name, list}) do
    {:noreply, {name, Todo.List.update_entry(list, id, update_fn)}}
  end

  def handle_cast({:delete_entry, id}, {name, list}) do
    {:noreply, {name, Todo.List.delete_entry(list, id)}}
  end

  def handle_call({:entries, date}, _from, {name, list}) do
    {:reply, {name, Todo.List.entries(list, date)}, {name, list}}
  end
end
