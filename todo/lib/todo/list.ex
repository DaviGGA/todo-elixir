defmodule Todo.List do
  defstruct next_id: 1, entries: %{}

  def new(entries \\ []) do
    Enum.reduce(
      entries,
      %Todo.List{},
      &add_entry(&2, &1)
    )
  end

  def add_entry(list, entry) do
    entry = Map.put(entry, :id, list.next_id)
    new_entries = Map.put(list.entries, list.next_id, entry)
    %Todo.List{list |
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
        %Todo.List{list | entries: new_entries}
    end
  end

  def delete_entry(list, id) do
    new_entries = Map.delete(list.entries, id)
    %Todo.List{list | entries: new_entries}
  end

  def entries(list, date) do
    list.entries
    |> Map.values
    |> Enum.filter(&(&1.date == date))
  end
end
