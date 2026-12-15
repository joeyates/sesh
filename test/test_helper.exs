ExUnit.start()

Mox.defmock(MockErlangSsh, for: ErlangSsh)
Application.put_env(:sesh, :ssh, MockErlangSsh)
Mox.defmock(MockErlangSshConnection, for: ErlangSshConnection)
Application.put_env(:sesh, :ssh_connection, MockErlangSshConnection)
