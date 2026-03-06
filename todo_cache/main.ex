Todo.System.start_link()

# {:ok, bobs_list} = Todo.Cache.server_process("bobs_list")
# {:ok, anas_list} = Todo.Cache.server_process("ana_list")

# Todo.Server.add_entry(bobs_list, %{date: ~D[2023-12-19], title: "Dentist appointment"})
# Todo.Server.add_entry(bobs_list, %{date: ~D[2023-12-20], title: "Meeting with client"})
# Todo.Server.add_entry(anas_list, %{date: ~D[2023-12-19], title: "Grocery shopping"})

# Todo.Server.entries(bobs_list, ~D[2023-12-19]) |> IO.inspect
