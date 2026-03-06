defmodule DatabaseServer do
  def start() do
    spawn(fn ->
      connection = :rand.uniform(1000)
      loop(connection)
    end)
  end

  def run_async(server_pid, query_def) do
    send(server_pid, {:run_query, self(), query_def})
  end

  def loop(connection) do
    receive do
      {:run_query, caller, query_def} ->
        query_result = run_query(connection, query_def)
        send(caller, {:query_result, query_result})
    end

    loop(connection)
  end

  def get_result do
    receive do
      {:query_result, value} -> value
    after 5000 -> {:error, :timeout}
    end

  end

  defp run_query(connection, query_def) do
    Process.sleep(2000)
    "Connection #{connection}: #{query_def} result"
  end
end

defmodule Calculator do

  def start() do
    spawn(fn -> loop(0) end)
  end

  def loop(state) do
    new_value = receive do
      {:add, value} -> state + value
      {:sub, value} -> state - value
      {:mul, value} -> state * value
      {:div, value} -> state / value
      {:value, caller} ->
        send(caller, {:response, state})
        state
    end

    loop(new_value)
  end

  def value(server_id) do
    send(server_id, {:value, self()})

    receive do
      {:response, value} -> value
    end
  end

  def add(server_id, val), do: send(server_id, {:add, val})
  def sub(server_pid, value), do: send(server_pid, {:sub, value})
  def mul(server_pid, value), do: send(server_pid, {:mul, value})
  def div(server_pid, value), do: send(server_pid, {:div, value})

end

p_id = Calculator.start()

Calculator.add(p_id, 2)
Calculator.add(p_id, 2)

Calculator.value(p_id) |> IO.puts
