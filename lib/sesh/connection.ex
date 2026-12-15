defmodule Sesh.Connection do
  @moduledoc """
  Represents an ssh connection and implements operations on the connection.
  """

  alias Sesh.ConnectionInfo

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
end
