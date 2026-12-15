defmodule Sesh.Result do
  @moduledoc """
  A structure representing the result of an ssh command invocation.

  ## Fields

    * `:status` - the command's exit status, or `nil` if the server
      did not report one.
    * `:stdout` - everything the command wrote to standard output.
    * `:stderr` - everything the command wrote to standard error.
  """

  @type t :: %__MODULE__{
          status: non_neg_integer() | nil,
          stdout: binary(),
          stderr: binary()
        }

  @enforce_keys [:status, :stdout, :stderr]
  defstruct @enforce_keys
end
