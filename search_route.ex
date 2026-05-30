defmodule SearchRoute do
  def start(node_count \\ 10_000, worker_count \\ 16) do
    graph = GraphGenerator.generate(node_count, 4, 10)

    run(graph, worker_count, node_count)
  end

  def run(graph, worker_count, node_count) do
    start_time = System.monotonic_time(:millisecond)

    source_node = :node_1
    target_node = String.to_atom("node_#{node_count}")

    state_pid = StateServer.start(target_node, graph)
    queue_pid = Queue.start(self())

    send(queue_pid, {:push, {source_node, 0, [source_node]}})

    workers =
      Enum.map(1..worker_count, fn _ ->
        Worker.start(queue_pid, state_pid)
      end)

    receive do
      :finished ->
        end_time = System.monotonic_time(:millisecond)
        execution_time = end_time - start_time

        Enum.each(workers, fn worker ->
          send(worker, :shutdown)
        end)

        send(state_pid, {:get, self()})

        receive do
          {:ok, state} ->
            IO.puts("""
            =====================================
            Nodes: #{node_count}
            Workers: #{worker_count}
            =====================================

            Result:
            Best cost: #{state.best_cost}
            Path size: #{length(state.best_path)}
            Visited nodes: #{map_size(state.visited)}
            Execution time: #{execution_time} ms
            """)

            {:ok, execution_time}
        end
    end
  end
end
