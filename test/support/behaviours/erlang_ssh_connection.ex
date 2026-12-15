defmodule ErlangSshConnection do
  @callback session_channel(term(), term()) :: {:ok, term()} | {:error, term()}
  @callback exec(term(), term(), term(), term()) :: :success | :failure | {:error, term()}
  @callback close(term(), term()) :: :ok
end
