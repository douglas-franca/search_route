defmodule Worker do
  def start(queue_pid, state_pid) do
    spawn(__MODULE__, :loop, [queue_pid, state_pid])
  end

  def loop(queue_pid, state_pid) do
    send(queue_pid, {:pop, self()})

    receive do
      {:value, {node, cost, path}} ->
        send(state_pid, {:check_state, node, cost, path, self()})

        receive do
          msg ->
            case msg do
              {:process, state} ->
                neighbors = Map.get(state.graph, node, [])

                Enum.each(neighbors, fn {neighbor, edge_cost} ->
                  new_cost = cost + edge_cost
                  new_path = path ++ [neighbor]
                  send(queue_pid, {:push, {neighbor, new_cost, new_path}})
                end)

                send(queue_pid, {:done, self()})
                loop(queue_pid, state_pid)

              :skip ->
                send(queue_pid, {:done, self()})
                loop(queue_pid, state_pid)

              other ->
                IO.puts("Worker received unexpected message")
                loop(queue_pid, state_pid)
            end
        end

      :empty ->
        :timer.sleep(5000)
        loop(queue_pid, state_pid)

      :shutdown ->
        :ok
    end
  end
end
