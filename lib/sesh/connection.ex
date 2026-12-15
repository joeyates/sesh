defmodule Sesh.Connection do
  @moduledoc """
  Represents an ssh connection and implements operations on the connection.
  """

  alias Sesh.ConnectionInfo
  alias Sesh.OutputCollector

  @enforce_keys [:connection_info]
  defstruct [
    :conn,
    :connection_info,
    silently_accept_hosts: false,
    user_interaction: false
  ]

  @doc ~S"""
  Creates a connection structure.

    iex> alias Sesh.Connection
    iex> alias Sesh.ConnectionInfo
    iex> info = %ConnectionInfo{host: "example.com"}
    iex> new(info)
    {:ok, %Connection{conn: nil, connection_info: %ConnectionInfo{host: "example.com"}}}
  """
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

  def connect(%__MODULE__{} = connection) do
    user_dir = connection.connection_info.user_dir || user_dir()

    with {:ok, conn} <-
           ssh().connect(
             to_charlist(connection.connection_info.host),
             connection.connection_info.port,
             silently_accept_hosts: connection.silently_accept_hosts,
             user: to_charlist(connection.connection_info.user),
             user_dir: to_charlist(user_dir),
             user_interaction: connection.user_interaction
           ) do
      {:ok, %{connection | conn: conn}}
    end
  end

  def close(%__MODULE__{conn: conn} = connection) when not is_nil(conn) do
    :ok = ssh().close(connection.conn)

    {:ok, %{connection | conn: nil}}
  end

  def exec(%__MODULE__{} = connection, command) when is_binary(command) do
    {:ok, chan} = ssh_connection().session_channel(connection.conn, :infinity)
    :success = ssh_connection().exec(connection.conn, chan, to_charlist(command), :infinity)
    collect(connection, chan, %OutputCollector{})
  end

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
