defmodule TodoApp.Application do
  use Application

  def start(_type, _args) do
    {options, _, _} = OptionParser.parse(System.argv(), switches: [file: :string])

    children = [
      {TodoApp, options}
    ]

    opts = [strategy: :one_for_one, name: TodoApp.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
