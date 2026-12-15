defmodule ErlangSsh do
  @callback connect(term(), term(), term()) :: {:ok, term()} | {:error, term()}
  @callback close(term()) :: :ok
end
