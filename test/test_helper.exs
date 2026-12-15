ExUnit.start()

Mox.defmock(MockErlangSsh, for: ErlangSsh)
Application.put_env(:sesh, :ssh, MockErlangSsh)
