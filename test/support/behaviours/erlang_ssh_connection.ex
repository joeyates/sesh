defmodule ErlangSshConnection do
  @callback session_channel(term(), term()) :: {:ok, term()}
  @callback exec(term(), term(), term(), term()) :: :success
end
