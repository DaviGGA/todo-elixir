defmodule TodoList do
  defstruct next_id: 1, entries: %{}

  def new(entries \\ []) do
    Enum.reduce(
      entries,
      %TodoList{},
      &add_entry(&2, &1)
    )
  end

  def add_entry(list, entry) do
    entry = Map.put(entry, :id, list.next_id)
    new_entries = Map.put(list.entries, list.next_id, entry)
    %TodoList{list |
      next_id: list.next_id + 1,
      entries: new_entries
    }
  end

  def update_entry(list, id, update_fn) do
    case Map.fetch(list.entries, id) do
      :error -> list
      { :ok, old_entry } ->
        new_entry = update_fn.(old_entry)
        new_entries = Map.put(list.entries, id, new_entry)
        %TodoList{list | entries: new_entries}
    end
  end

  def delete_entry(list, id) do
    new_entries = Map.delete(list.entries, id)
    %TodoList{list | entries: new_entries}
  end

  def entries(list, date) do
    list.entries
    |> Map.values
    |> Enum.filter(&(&1.date == date))
  end
end

defmodule TodoList.CsvImporter do

  def import(path) do
    File.stream!(path)
    |> Stream.map(&String.trim/1)
    |> Stream.map(&line_to_entry/1)
    |> Enum.to_list
    |> TodoList.new
  end

  defp line_to_entry(line) do
    [date, title] = String.split(line, ",")
    %{date: date, title: title}
  end

end

defmodule TodoListServer do

  def start(), do: GenServer.start(TodolistCallback, nil, name: __MODULE__)

  def add_entry(entry) do
    GenServer.cast(__MODULE__, {:add_entry, entry})
  end

  def update_entry(id, update_fn) do
    GenServer.cast(__MODULE__, {:update_entry, id, update_fn})
  end

  def delete_entry(id) do
    GenServer.cast(__MODULE__, {:delete_entry, id})
  end

  def entries(date) do
    GenServer.call(__MODULE__, {:entries, date})
  end

end

defmodule TodolistCallback do
  use GenServer

  def init(_arg), do: {:ok, TodoList.new()}

  def handle_cast({:add_entry, entry}, state) do
    {:noreply, TodoList.add_entry(state, entry)}
  end

  def handle_cast({:update_entry, id, update_fn}, state) do
    {:noreply, TodoList.update_entry(state, id, update_fn)}
  end

  def handle_cast({:delete_entry, id}, state) do
    {:noreply, TodoList.delete_entry(state, id)}
  end

  def handle_call({:entries, date}, _from, state) do
    {:reply, TodoList.entries(state, date), state}
  end
end

defmodule ServerProcess do
  def start(callback_module) do
    spawn(fn ->
      initial_state = callback_module.init()
      loop(callback_module, initial_state)
    end)
  end

  def loop(callback_module, current_state) do
    receive do
      {:call, request, caller} ->
        {response, new_state} =
          callback_module.handle_call(
            request,
            current_state
          )

        send(caller, {:response, response})
        loop(callback_module, new_state)
      {:cast, request} ->
        new_state = callback_module.handle_cast(
          request,
          current_state
        )
        loop(callback_module, new_state)
    end

  end

  def call(server_pid, request) do
    send(server_pid, {:call, request, self()})

    receive do
      {:response, response} -> response
    end
  end

  def cast(server_pid, request) do
    send(server_pid, {:cast, request})
  end
end

TodoListServer.start()

TodoListServer.add_entry(%{date: ~D[2026-01-16], title: "Movies"})
TodoListServer.add_entry(%{date: ~D[2026-01-17], title: "Movies"})
TodoListServer.add_entry(%{date: ~D[2026-01-16], title: "Books"})

TodoListServer.entries(~D[2026-01-16]) |> IO.inspect
