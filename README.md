# erm

`erm` is a record/replay HTTP proxy for building reliable mocks around complex, slow, or unreliable upstream services.

The project aims to be simple to operate, easy to inspect, correct in how it captures HTTP traffic, and performant enough to sit in front of real development and test workloads.


## Why

Mocking HTTP services is often easy for simple JSON APIs and painful for everything else: streaming responses, flaky services, expensive calls, unusual headers, large bodies, and timing-sensitive behavior.

`erm` is intended to make those cases practical by recording real traffic once and replaying it later from editable, inspectable files.

## Logging

Set log levels with `RUST_LOG`, in [`EnvFilter` syntax](https://docs.rs/tracing-subscriber/latest/tracing_subscriber/filter/struct.EnvFilter.html). Each crate logs under its own target, and its modules under `<target>::<module>` (e.g. `erm_record::storage::fs_recorder`):

| Target | Crate |
| --- | --- |
| `erm` | the main binary |
| `erm_ir` | HTTP representations and recording formats |
| `erm_record` | forwarding and recording |
| `erm_replay` | replaying recordings |

The four share the global level: `--debug`, else a bare level such as `RUST_LOG=warn`, else info. A `<target>=<level>` directive changes only that crate, e.g. `RUST_LOG=info,erm=debug` for the binary. Without a bare level, as in `RUST_LOG=erm=debug`, dependencies such as `hyper` log nothing, as with plain `EnvFilter`.

## Cargo profiles

- **Development** — `cargo build` uses Cargo’s default `dev` profile. Local `cargo test` uses `test`, which inherits `dev`.
- **CI** — `cargo test --profile ci --workspace` keeps debug assertions and source locations for backtraces, with incremental compilation disabled. Run `just workspace` for the per-crate checks of CI.
- **Release** — `cargo build --release` uses fat LTO. Nix package builds and their tests use this profile too.

## Running CI checks locally

`just --list` shows the checks, and `just all` runs them. With Nix installed, each recipe builds a
flake check, defined in a file of `nix/checks`, so new files must be tracked by git. Without Nix, it
runs the same tools from `PATH`.

`nix flake check -L` runs every flake check, including the two NixOS VM tests on Linux.
