# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-12-15

### Added

- `Sesh.ConnectionInfo` to describe the host, port, user and key directory
  of an ssh connection.
- `Sesh.Connection.new/2` to create a connection, with the
  `:silently_accept_hosts` and `:user_interaction` options.
- `Sesh.Connection.connect/1` and `Sesh.Connection.close/1` to open and
  close a connection.
- `Sesh.Connection.exec/2` to run a command and wait for it to finish,
  returning its output and exit status as a `Sesh.Result`, or
  `{:error, reason}` if the command cannot be started.

[0.1.0]: https://github.com/joeyates/sesh/releases/tag/v0.1.0
