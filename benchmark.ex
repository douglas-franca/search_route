defmodule Benchmark do
  def run(node_count) do
    graph = GraphGenerator.generate(node_count, 4, 10)

    results =
      for worker_count <- [1, 2, 4, 8, 16] do
        times =
          for _ <- 1..5 do
            {:ok, time} = SearchRoute.run(graph, worker_count, node_count)
            time
          end

        avg = Enum.sum(times) / length(times)

        IO.puts("Workers #{worker_count} -> #{avg} ms")

        {worker_count, avg}
      end

    results
  end
end
