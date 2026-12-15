defmodule Sesh.ConnectionTest do
  use ExUnit.Case, async: true

  import Mox, only: [expect: 3]
  import Sesh.Connection

  alias Sesh.ConnectionInfo

  doctest Sesh.Connection, import: true

  describe "connect/1" do
    setup do
      info = %ConnectionInfo{host: "example.com"}
      {:ok, connection} = new(info)

      {:ok, %{connection: connection}}
    end

    test "stores the connection", %{connection: connection} do
      conn = "the conn"
      expect(MockErlangSsh, :connect, fn _host, _port, _opts -> {:ok, conn} end)

      {:ok, connection} = connect(connection)

      assert connection.conn == conn
    end

    test "returns an error tuple on failure", %{connection: connection} do
      expect(MockErlangSsh, :connect, fn _host, _port, _opts -> {:error, :fail} end)

      {:error, :fail} = connect(connection)
    end
  end
end
