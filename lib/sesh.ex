defmodule Sesh do
  @moduledoc """
  An Elixir ssh client, wrapping Erlang's `:ssh` application.

  ## Usage

  Describe the host with a `Sesh.ConnectionInfo`, create a
  `Sesh.Connection`, connect, run commands and close the connection:

      info = %Sesh.ConnectionInfo{host: "example.com", user: "deploy"}
      {:ok, connection} = Sesh.Connection.new(info)
      {:ok, connection} = Sesh.Connection.connect(connection)
      {:ok, result} = Sesh.Connection.exec(connection, "uptime")
      result.status
      #=> 0
      result.stdout
      #=> " 10:12:01 up 12 days,  3:04,  1 user,  load average: 0.00, 0.01, 0.05\\n"
      {:ok, _connection} = Sesh.Connection.close(connection)

  Each command's output and exit status are returned as a `Sesh.Result`.
  """
end
