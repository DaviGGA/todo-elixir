defmodule Todo.Callback do
  use GenServer
  @expiry_idle :timer.seconds(10)

  def init(name) do
    IO.puts("Starting to-do Server.")
    {:ok, {name, nil}, {:continue, :init}}
  end

  def handle_continue(:init, {name, nil}) do
    todo_list = Todo.Database.get(name) || Todo.List.new()
    {:noreply, {name, todo_list}, @expiry_idle}
  end

  def handle_cast({:add_entry, entry}, {name, list}) do
    new_list = Todo.List.add_entry(list, entry)
    Todo.Database.store(name, new_list)
    {:noreply, {name, new_list}, @expiry_idle}
  end

  def handle_cast({:update_entry, id, update_fn}, {name, list}) do
    updated_list = Todo.List.update_entry(list, id, update_fn)
    {:noreply, {name, updated_list}, @expiry_idle}
  end

  def handle_cast({:delete_entry, id}, {name, list}) do
    {:noreply, {name, Todo.List.delete_entry(list, id), @expiry_idle}}
  end

  def handle_call({:entries, date}, _from, {name, list}) do
    {
      :reply,
      {name, Todo.List.entries(list, date)},
      {name, list},
      @expiry_idle
    }
  end

  def handle_info(:timeout, {name, todo_list}) do
    IO.puts("Stopping to-do server for #{name}")
    {:stop, :normal, {name, todo_list}}
  end
end
