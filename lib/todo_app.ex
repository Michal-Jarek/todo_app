defmodule TodoApp do
  use Agent

  @moduledoc """
  Documentation for `TodoApp`.
  """

  @spec start_link() :: {:error, any()} | {:ok, pid()}
  def start_link(_opts \\ []) do
    Agent.start_link(fn -> {1, []} end, name: __MODULE__)
  end

  @doc "Add new task"
  @spec add(any()) :: :ok
  def add(description) do
    Agent.update(__MODULE__, fn {next_id, tasks} ->
      new_task = %{id: next_id, desc: description, completed: false}
      IO.puts("Dodano zadanie: \"#{description}\"")
      {next_id + 1, tasks ++ [new_task]}
    end)
  end

  @doc "show todo list"
  @spec list() :: :ok
  def list do
    {_, tasks} = Agent.get(__MODULE__, & &1)

    tasks
    |> Enum.each(fn task ->
      status = if task.completed, do: "[X]", else: "[ ]"
      IO.puts("#{task.id}. #{status} #{task.desc}")
    end)
  end

  @doc "mark task as ready"
  @spec complete(any()) :: :ok
  def complete(id) do
    Agent.update(__MODULE__, fn {next_id, tasks} ->
      new_tasks =
        Enum.map(tasks, fn
          %{id: ^id} = t ->
            IO.puts("Zadanie ukończone: \"#{t.desc}\"")
            %{t | completed: true}

          t ->
            t
        end)

      {next_id, new_tasks}
    end)
  end

  @doc "remove a task from list"
  @spec remove(any()) :: :ok
  def remove(id) do
    Agent.update(__MODULE__, fn {next_id, tasks} ->
      task_to_remove = Enum.find(tasks, &(&1.id == id))
      if task_to_remove, do: IO.puts("Usunięto zadanie: \"#{task_to_remove.desc}\"")

      new_tasks = Enum.filter(tasks, &(&1.id != id))
      {next_id, new_tasks}
    end)
  end
end
