defmodule Sesh.OutputCollector do
  @moduledoc false

  alias Sesh.Result

  defstruct [:status, stdout: [], stderr: []]

  @doc ~S"""
  Add normal output.

      iex> stdout(%Sesh.OutputCollector{}, "foo")
      %Sesh.OutputCollector{stdout: ["foo"]}
  """
  def stdout(%__MODULE__{stdout: stdout} = collector, part) do
    %{collector | stdout: [part | stdout]}
  end

  @doc ~S"""
  Add error output.

      iex> stderr(%Sesh.OutputCollector{}, "ouch")
      %Sesh.OutputCollector{stderr: ["ouch"]}
  """
  def stderr(%__MODULE__{stderr: stderr} = collector, part) do
    %{collector | stderr: [part | stderr]}
  end

  @doc ~S"""
  Set the exit status.

      iex> status(%Sesh.OutputCollector{}, 127)
      %Sesh.OutputCollector{status: 127}

  Fails when a non-integer is supplied

      iex> status(%Sesh.OutputCollector{}, "error")
      ** (FunctionClauseError) no function clause matching in Sesh.OutputCollector.status/2
  """
  def status(%__MODULE__{} = collector, status) when is_integer(status) do
    %{collector | status: status}
  end

  @doc ~S"""
  Transform into a Result.

      iex> to_result(%Sesh.OutputCollector{stdout: [~c' there!', ~c'Hi'], stderr: [~c'Failed!'], status: 1})
      %Sesh.Result{stdout: "Hi there!", stderr: "Failed!", status: 1}
  """
  def to_result(%__MODULE__{} = collector) do
    stdout = as_string(collector.stdout)
    stderr = as_string(collector.stderr)
    %Result{status: collector.status, stdout: stdout, stderr: stderr}
  end

  defp as_string(parts) do
    parts
    |> Enum.reverse()
    |> IO.iodata_to_binary()
  end
end
