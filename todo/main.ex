{:ok, pid} =Todo.Server.start()

Todo.Server.add_entry(pid, %{date: ~D[2026-01-16], title: "Movies"})
Todo.Server.add_entry(pid, %{date: ~D[2026-01-17], title: "Movies"})
Todo.Server.add_entry(pid, %{date: ~D[2026-01-16], title: "Books"})

Todo.Server.entries(~D[2026-01-16]) |> IO.inspect
