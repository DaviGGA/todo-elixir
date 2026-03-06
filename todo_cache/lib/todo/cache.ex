defmodule Todo.Cache do
  use GenServer

  def init(_) do
    IO.puts("Starting to-do cache.")
    {:ok, %{}}
  end

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end
  def server_process(name), do:
    GenServer.call(__MODULE__, {:server_process, name})

  def handle_call({:server_process, name}, _from , server_list) do
    case Map.fetch(server_list, name) do
      {:ok, pid} ->
        found_server(pid, server_list)
      :error ->
        create_new_server(name, server_list)
    end
  end

  defp found_server(pid, server_list), do: {:reply, pid, server_list}
  defp create_new_server(name, server_list) do
    new_server = Todo.Server.start_link(name)
    {
      :reply,
      new_server,
      Map.put(server_list,name, new_server)
    }
  end
end
