defmodule Sesh.ConnectionTest do
  use ExUnit.Case, async: true

  import Mox, only: [expect: 3, verify_on_exit!: 1]
  import Sesh.Connection

  alias Sesh.ConnectionInfo

  doctest Sesh.Connection, import: true

  @conn "the conn"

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
end
