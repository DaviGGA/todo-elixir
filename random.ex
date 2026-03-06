defmodule Exercice do

  def lines_length!(path) do
    File.stream!(path)
    |> Stream.map(&String.trim_trailing(&1, "\n"))
    |> Stream.map(&String.length/1)
    |> Enum.to_list
  end

  def longest_line_length!(path) do
    File.stream!(path)
    |> Stream.map(&String.trim_trailing(&1, "\n"))
    |> Stream.map(&String.length/1)
    |> Enum.max
  end

  def longest_line!(path) do
    File.stream!(path)
    |> Stream.map(&String.trim_trailing(&1, "\n"))
    |> Enum.max_by(&String.length/1)
  end

  def words_per_line!(path) do
    File.stream!(path)
    |> Stream.map(&String.trim_trailing(&1, "\n"))
    |> Stream.map(&(String.split(&1)))
    |> Stream.map(&Enum.count/1)
    |> Enum.to_list
  end

end

Exercice.lines_length!("./test.txt") |> IO.inspect
Exercice.longest_line_length!("./test.txt") |> IO.inspect
Exercice.longest_line!("./test.txt") |> IO.inspect
Exercice.words_per_line!("./test.txt") |> IO.inspect
