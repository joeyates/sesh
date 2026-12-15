defmodule ErlangSsh do
  @callback connect(term(), term(), term()) :: {:ok, term()} | {:error, term()}
end
