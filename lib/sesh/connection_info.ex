defmodule Sesh.ConnectionInfo do
  @moduledoc """
  Holds configuration information for an ssh connection.

  ## Fields

    * `:host` (required) - the host name or IP address to connect to.
    * `:port` - the port the ssh server listens on. Defaults to `22`.
    * `:user` - the name of the user to log in as.
    * `:user_dir` - the directory holding the user's ssh keys and
      `known_hosts` file. When `nil`, `~/.ssh` is used.
  """

  @type t :: %__MODULE__{
          host: String.t(),
          port: :inet.port_number(),
          user: String.t() | nil,
          user_dir: Path.t() | nil
        }

  @enforce_keys [:host]
  defstruct [:host, :user, :user_dir, port: 22]
end
