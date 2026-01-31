defmodule TodoApp do
  use Agent

  @moduledoc """
  Documentation for `TodoApp`.
  """

  @spec start_link() :: {:error, any()} | {:ok, pid()}
  def start_link(opts \\ []) do
    file_path = Keyword.get(opts, :file)
    initial_state = load_from_file(file_path)
    Agent.start_link(fn -> initial_state end, name: __MODULE__)
  end

  @doc "Add new task"
  @spec add(any()) :: :ok
  def add(description) do
    Agent.update(__MODULE__, fn state ->
      new_task = %{id: state.next_id, desc: description, completed: false}
      new_state = %{state | next_id: state.next_id + 1, tasks: [new_task | state.tasks]}

      IO.puts("Dodano zadanie: \"#{description}\"")
      save_to_file(new_state)
    end)
  end

  @doc "show todo list"
  @spec list() :: :ok
  def list do
    state = Agent.get(__MODULE__, & &1)

    state.tasks
    |> Enum.reverse()
    |> Enum.each(fn task ->
      status = if task.completed, do: "[X]", else: "[ ]"
      IO.puts("#{task.id}. #{status} #{task.desc}")
    end)
  end

  @doc "mark task as ready"
  @spec complete(any()) :: :ok
  def complete(id) do
    Agent.update(__MODULE__, fn state ->
      new_tasks =
        Enum.map(state.tasks, fn
          %{id: ^id} = t ->
            IO.puts("Zadanie ukończone: \"#{t.desc}\"")
            %{t | completed: true}

          t ->
            t
        end)

      new_state = %{state | tasks: new_tasks}
      save_to_file(new_state)
    end)
  end

  @doc "remove a task from list"
  @spec remove(pos_integer()) :: :ok
  def remove(id) do
    Agent.update(__MODULE__, fn state ->
      task_to_remove = Enum.find(state.tasks, &(&1.id == id))
      if task_to_remove, do: IO.puts("Usunięto zadanie: \"#{task_to_remove.desc}\"")

      new_state = %{state | tasks: Enum.filter(state.tasks, &(&1.id != id))}
      save_to_file(new_state)
    end)
  end

  defp save_to_file(%{file: nil} = state), do: state

  defp save_to_file(%{file: path} = state) do
    path |> Path.dirname() |> File.mkdir_p!()

    data = {state.next_id, state.tasks}
    File.write!(path, :erlang.term_to_binary(data))

    state
  end

  defp load_from_file(nil), do: %{next_id: 1, tasks: [], file: nil}

  defp load_from_file(path) do
    case File.read(path) do
      {:ok, binary} ->
        {next_id, tasks} = :erlang.binary_to_term(binary)
        %{next_id: next_id, tasks: tasks, file: path}

      {:error, _} ->
        %{next_id: 1, tasks: [], file: path}
    end
  end
end
