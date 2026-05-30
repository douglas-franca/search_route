defmodule Queue do
  def start(search_pid) do
    initial_state = %{
      search_pid: search_pid,
      active_workers: 0,
      queue: :queue.new()
    }

    spawn(__MODULE__, :loop, [initial_state])
  end

  def loop(state) do

    receive do
      {:push, item} ->
        queue = :queue.in(item, state.queue)
        loop(%{state | queue: queue})

      {:done, _worker_pid} ->
        active_workers = state.active_workers - 1

        if :queue.is_empty(state.queue) and active_workers == 0 do
          send(state.search_pid, :finished)
        end

        loop(%{state | active_workers: active_workers})

      {:pop, sender} ->
        case :queue.out(state.queue) do
          {{:value, item}, new_queue} ->
            send(sender, {:value, item})

            loop(%{
              state
              | queue: new_queue,
                active_workers: state.active_workers + 1
            })

          {:empty, _} ->
            send(sender, :empty)
            loop(state)
        end
    end
  end
end
