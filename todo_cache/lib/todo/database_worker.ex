defmodule Todo.Database.Worker do
  use GenServer

  @db_folder "./persist"

  def start_link({folder_name, w_id}) do
    IO.puts("Starting database worker #{w_id}")
    GenServer.start_link(__MODULE__, folder_name, name: via_tuple(w_id))
  end

  def store(worker_pid, key, data) do
    GenServer.cast(via_tuple(worker_pid), {:store, key, data})
  end

  def get(worker_pid, key) do
    GenServer.call(via_tuple(worker_pid), {:get, key})
  end

  defp via_tuple(worker_id) do
    Todo.ProcessRegistry.via_tuple({__MODULE__, worker_id})
  end

  def init(folder_name) do
    File.mkdir_p!(folder_name)
    {:ok, nil}
  end

  def handle_cast({:store, key, data}, state) do
    IO.inspect("Storing key #{key} from worker #{inspect(self())}")

    key
    |> file_name
    |> File.write(:erlang.term_to_binary(data))

    {:noreply, state}
  end

  def handle_call({:get, key}, _from, state) do
    IO.inspect("Getting key #{key} from worker #{inspect(self())}")

    data = case File.read(file_name(key)) do
      {:ok, content} -> :erlang.binary_to_term(content)
      _ -> nil
    end

    {:reply, data, state}
  end

  defp file_name(key) do
    Path.join(@db_folder, to_string(key))
  end
end
