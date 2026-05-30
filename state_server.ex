defmodule StateServer do
  def start(target_node, graph) do
    initial_state = %{
      target_node: target_node,
      graph: graph,
      best_cost: :infinity,
      best_path: [],
      visited: %{}
    }

    spawn(__MODULE__, :loop, [initial_state])
  end

  def loop(state) do
    receive do
      {:get, sender} ->
        send(sender, {:ok, state})
        loop(state)

      {:check_state, node, cost, path, sender} ->
        current_best = Map.get(state.visited, node)

        cond do
          state.best_cost != :infinity and cost >= state.best_cost ->
            send(sender, :skip)
            loop(state)

          current_best != nil and cost >= current_best ->
            send(sender, :skip)
            loop(state)

          node == state.target_node and better_cost?(cost, state.best_cost) ->
            new_state = %{
              state
              | best_cost: cost,
                best_path: path
            }

            send(sender, :skip)

            loop(new_state)

          current_best == nil ->
            updated_state = %{state | visited: Map.put(state.visited, node, cost)}

            send(sender, {:process, updated_state})

            loop(updated_state)

          cost < current_best ->
            updated_state = %{state | visited: Map.put(state.visited, node, cost)}

            send(sender, {:process, updated_state})

            loop(updated_state)

          true ->
            send(sender, :skip)

            loop(state)
        end

      {:shutdown} ->
        :ok
    end
  end

  defp better_cost?(_cost, :infinity), do: true
  defp better_cost?(cost, best_cost), do: cost < best_cost
end
