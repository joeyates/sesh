defmodule Sesh.Connection do
  @moduledoc """
  Represents an ssh connection and implements operations on the connection.

  A connection is created with `new/2`, opened with `connect/1`, used to run
  commands with `exec/2` and closed with `close/1`. See `Sesh` for an example.
  """

  alias Sesh.ConnectionInfo
  alias Sesh.OutputCollector

  @type t :: %__MODULE__{
          conn: :ssh.connection_ref() | nil,
          connection_info: ConnectionInfo.t(),
          silently_accept_hosts: boolean(),
          user_interaction: boolean()
        }

  @enforce_keys [:connection_info]
  defstruct [
    :conn,
    :connection_info,
    silently_accept_hosts: false,
    user_interaction: false
  ]

  @doc ~S"""
  Creates a connection structure.

  This does not open the connection: call `connect/1` to do that.

  ## Options

  `opts` is a map, which may contain:

    * `:silently_accept_hosts` - when `true`, accept host keys that are
      not in `known_hosts` without asking. Defaults to `false`.
    * `:user_interaction` - when `true`, allow `:ssh` to prompt the user,
      for example for a password or to accept an unknown host key.
      Defaults to `false`.

  ## Examples

      iex> alias Sesh.Connection
      iex> alias Sesh.ConnectionInfo
      iex> info = %ConnectionInfo{host: "example.com"}
      iex> new(info)
      {:ok, %Connection{conn: nil, connection_info: %ConnectionInfo{host: "example.com"}}}
  """
  @spec new(ConnectionInfo.t(), map()) :: {:ok, t()}
  def new(%ConnectionInfo{} = info, opts \\ %{}) do
    silently_accept_hosts = Map.get(opts, :silently_accept_hosts, false)
    user_interaction = Map.get(opts, :user_interaction, false)

    {
      :ok,
      %__MODULE__{
        connection_info: info,
        silently_accept_hosts: silently_accept_hosts,
        user_interaction: user_interaction
      }
    }
  end

  @doc """
  Opens the ssh connection.

  If `:user_dir` is not set in the connection's `Sesh.ConnectionInfo`,
  keys and `known_hosts` are read from `~/.ssh`.

  Returns `{:ok, connection}` with the connection open, or
  `{:error, reason}` as returned by `:ssh.connect/3`.
  """
  @spec connect(t()) :: {:ok, t()} | {:error, term()}
  def connect(%__MODULE__{} = connection) do
    user_dir = connection.connection_info.user_dir || user_dir()

    opts = [
      silently_accept_hosts: connection.silently_accept_hosts,
      user_dir: to_charlist(user_dir),
      user_interaction: connection.user_interaction
    ]

    opts =
      if connection.connection_info.user do
        Keyword.put(opts, :user, to_charlist(connection.connection_info.user))
      else
        opts
      end

    with {:ok, conn} <-
           ssh().connect(
             to_charlist(connection.connection_info.host),
             connection.connection_info.port,
             opts
           ) do
      {:ok, %{connection | conn: conn}}
    end
  end

  @doc """
  Closes an open connection.

  Returns `{:ok, connection}`, where the connection can be opened again
  with `connect/1`. Raises `FunctionClauseError` if the connection is
  not open.
  """
  @spec close(t()) :: {:ok, t()}
  def close(%__MODULE__{conn: conn} = connection) when not is_nil(conn) do
    :ok = ssh().close(connection.conn)

    {:ok, %{connection | conn: nil}}
  end

  @doc """
  Runs `command` on the remote host and waits for it to finish.

  Returns `{:ok, result}`, where `result` is a `Sesh.Result` holding the
  command's output and exit status. A command that exits with a non-zero
  status still returns `{:ok, result}`: check `result.status`.

  There is no timeout: the call blocks until the remote command finishes.
  The output arrives as messages in the calling process's mailbox.

  Returns `{:error, reason}` if a session channel cannot be opened, or if
  the command cannot be started. When the server refuses to run the
  command, `reason` is `:exec_failed`. Otherwise it is the reason given
  by `:ssh_connection`.
  """
  @spec exec(t(), String.t()) :: {:ok, Sesh.Result.t()} | {:error, term()}
  def exec(%__MODULE__{} = connection, command) when is_binary(command) do
    with {:ok, chan} <- ssh_connection().session_channel(connection.conn, :infinity),
         :ok <- start(connection, chan, command) do
      collect(connection, chan, %OutputCollector{})
    end
  end

  defp start(connection, chan, command) do
    case ssh_connection().exec(connection.conn, chan, to_charlist(command), :infinity) do
      :success ->
        :ok

      failure ->
        ssh_connection().close(connection.conn, chan)
        {:error, exec_error_reason(failure)}
    end
  end

  defp exec_error_reason(:failure), do: :exec_failed
  defp exec_error_reason({:error, reason}), do: reason

  defp collect(connection, chan, collector) do
    conn = connection.conn

    receive do
      {:ssh_cm, ^conn, {:data, ^chan, 0, data}} ->
        collect(connection, chan, OutputCollector.stdout(collector, data))

      {:ssh_cm, ^conn, {:data, ^chan, 1, data}} ->
        collect(connection, chan, OutputCollector.stderr(collector, data))

      {:ssh_cm, ^conn, {:eof, ^chan}} ->
        collect(connection, chan, collector)

      {:ssh_cm, ^conn, {:exit_status, ^chan, status}} ->
        collect(connection, chan, OutputCollector.status(collector, status))

      {:ssh_cm, ^conn, {:closed, ^chan}} ->
        {:ok, OutputCollector.to_result(collector)}
    end
  end

  defp user_dir do
    Path.join(System.user_home!(), ".ssh")
  end

  ############################################
  # Dependencies mocked in test
  defp ssh, do: Application.get_env(:sesh, :ssh, :ssh)
  defp ssh_connection, do: Application.get_env(:sesh, :ssh_connection, :ssh_connection)
end
