defmodule Sesh.ConnectionTest do
  use ExUnit.Case, async: true

  import Mox, only: [expect: 3, verify_on_exit!: 1]
  import Sesh.Connection

  alias Sesh.ConnectionInfo

  doctest Sesh.Connection, import: true

  @conn "the conn"
  @channel "the channel"

  setup :verify_on_exit!

  describe "connect/1" do
    setup do
      info = %ConnectionInfo{host: "example.com"}
      {:ok, connection} = new(info)

      {:ok, %{connection: connection}}
    end

    test "stores the connection", %{connection: connection} do
      expect(MockErlangSsh, :connect, fn _host, _port, _opts -> {:ok, @conn} end)

      {:ok, connection} = connect(connection)

      assert connection.conn == @conn
    end

    test "returns an error tuple on failure", %{connection: connection} do
      expect(MockErlangSsh, :connect, fn _host, _port, _opts -> {:error, :fail} end)

      {:error, :fail} = connect(connection)
    end
  end

  describe "close/1" do
    setup do
      info = %ConnectionInfo{host: "example.com"}
      {:ok, connection} = new(info)
      connection = %{connection | conn: @conn}

      {:ok, %{connection: connection}}
    end

    test "calls :ssh.close/1", %{connection: connection} do
      expect(MockErlangSsh, :close, fn _conn -> :ok end)

      close(connection)
    end

    test "returns the struct with conn unset", %{connection: connection} do
      expect(MockErlangSsh, :close, fn _conn -> :ok end)

      {:ok, connection} = close(connection)
      assert connection.conn == nil
    end

    test "fails if there is no active connection", %{connection: connection} do
      connection = %{connection | conn: nil}

      assert_raise FunctionClauseError, fn -> close(connection) end
    end
  end

  describe "exec/2" do
    alias Sesh.Result

    setup do
      info = %ConnectionInfo{host: "example.com"}
      {:ok, connection} = new(info)
      connection = %{connection | conn: @conn}

      expect(MockErlangSshConnection, :session_channel, fn @conn, :infinity -> {:ok, @channel} end)

      {:ok, %{connection: connection}}
    end

    test "calls :ssh_connection.exec/4", %{connection: connection} do
      expect(MockErlangSshConnection, :exec, fn @conn, _chan, _command, :infinity -> :success end)
      respond([], 0)

      {:ok, %Result{}} = exec(connection, "ciao")
    end

    test "responds with the command's output", %{connection: connection} do
      expect(MockErlangSshConnection, :exec, fn @conn, _chan, _command, :infinity -> :success end)
      respond([{0, ~c"/root"}], 0)

      {:ok, %Result{stdout: "/root"}} = exec(connection, "pwd")
    end

    test "responds with the command's error output", %{connection: connection} do
      expect(MockErlangSshConnection, :exec, fn @conn, _chan, _command, :infinity -> :success end)
      respond([{1, ~c"Command not found"}], 1)

      {:ok, %Result{stderr: "Command not found"}} = exec(connection, "pwd")
    end

    test "responds with the command's status", %{connection: connection} do
      expect(MockErlangSshConnection, :exec, fn @conn, _chan, _command, :infinity -> :success end)
      respond([], 127)

      {:ok, %Result{status: 127}} = exec(connection, "pwd")
    end

    test "returns an error if the server refuses the command", %{connection: connection} do
      expect(MockErlangSshConnection, :exec, fn @conn, @channel, _command, :infinity ->
        :failure
      end)

      expect(MockErlangSshConnection, :close, fn @conn, @channel -> :ok end)

      {:error, :exec_failed} = exec(connection, "pwd")
    end

    test "returns an error if the command cannot be started", %{connection: connection} do
      expect(MockErlangSshConnection, :exec, fn @conn, @channel, _command, :infinity ->
        {:error, :closed}
      end)

      expect(MockErlangSshConnection, :close, fn @conn, @channel -> :ok end)

      {:error, :closed} = exec(connection, "pwd")
    end

    defp respond(streams_and_data, status) do
      for {stream, data} <- streams_and_data do
        send(self(), {:ssh_cm, @conn, {:data, @channel, stream, data}})
      end

      send(self(), {:ssh_cm, @conn, {:eof, @channel}})
      send(self(), {:ssh_cm, @conn, {:exit_status, @channel, status}})
      send(self(), {:ssh_cm, @conn, {:closed, @channel}})
    end
  end

  describe "exec/2 when no session channel can be opened" do
    test "returns an error" do
      info = %ConnectionInfo{host: "example.com"}
      {:ok, connection} = new(info)
      connection = %{connection | conn: @conn}

      expect(MockErlangSshConnection, :session_channel, fn @conn, :infinity ->
        {:error, :timeout}
      end)

      {:error, :timeout} = exec(connection, "pwd")
    end
  end
end
