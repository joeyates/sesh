defmodule Sesh.Result do
  @enforce_keys [:status, :stdout, :stderr]
  defstruct @enforce_keys
end
