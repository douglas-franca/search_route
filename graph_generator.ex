defmodule GraphGenerator do
  def test do
    graph = generate(10, 3, 10)
    IO.inspect(graph, label: "Generated Graph")
  end

  def generate(num_nodes, extra_edges_per_node, max_cost) do
    nodes = Enum.map(1..num_nodes, &:"node_#{&1}")

    graph =
      Enum.reduce(1..(num_nodes - 1), %{}, fn i, acc ->
        current = :"node_#{i}"
        next = :"node_#{i + 1}"

        acc
        |> add_edge(current, next, random_cost(max_cost))
        |> add_edge(next, current, random_cost(max_cost))
      end)

    Enum.reduce(nodes, graph, fn node, acc ->
      extra_edges = :rand.uniform(extra_edges_per_node)

      Enum.reduce(
        Enum.take_random(nodes -- [node], extra_edges),
        acc,
        fn neighbor, graph ->
          add_edge(graph, node, neighbor, random_cost(max_cost))
        end
      )
    end)
  end

  defp add_edge(graph, from, to, cost) do
    Map.update(graph, from, [{to, cost}], fn edges ->
      [{to, cost} | edges]
    end)
  end

  defp random_cost(max_cost) do
    :rand.uniform(max_cost)
  end
end
