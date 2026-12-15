# Sesh

An Elixir ssh client, wrapping Erlang's `:ssh` application.

## Installation

```elixir
def deps do
  [
    {:sesh, "~> 0.1.0"}
  ]
end
```

## Usage

```elixir
info = %Sesh.ConnectionInfo{host: "example.com", user: "deploy"}
{:ok, connection} = Sesh.Connection.new(info)
{:ok, connection} = Sesh.Connection.connect(connection)
{:ok, result} = Sesh.Connection.exec(connection, "uptime")
IO.puts(result.stdout)
{:ok, _connection} = Sesh.Connection.close(connection)
```

`exec/2` returns a `Sesh.Result` with the command's `stdout`, `stderr`
and exit `status`.
