defmodule Sesh.ConnectionInfo do
  @enforce_keys [:host]
  defstruct [:host, :user, :user_dir, port: 22]
end
