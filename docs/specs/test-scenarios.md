# Storage test scenarios

Scenarios that check [the storage requirements](requirements.md). Each scenario lists the requirements it covers, and every requirement has at least one scenario.

## Levels

Each scenario runs at the lowest level that can observe its requirements.

| Level | Where | How | Use it for |
|---|---|---|---|
| Unit | `#[cfg(test)]` beside the code, in the crate that owns it | In process, with real values or a real temp dir, no sockets | `Id` and formats in `erm-ir`, the recorder in `erm-record`, the loader in `erm-replay`, CLI parsing in the binary |
| Integration | The binary's tests, which serve a handler on loopback in front of an in-process upstream, as `src/record.rs` does | In process, with real HTTP and a real temp dir | Behaviour that spans HTTP handling and storage |
| E2E | The `e2e/` Python suite (`tests/integration/` on `main`), on the built `erm` binary | Child process, loopback HTTP | Startup, exit status, output, signals, and restarts between Recording and Replaying |
| Build | `just check-workspace` and other CI checks | No runtime | Structure that has no runtime behaviour |

Conventions:

- Unless a scenario says otherwise, it runs with every compiled-in format and, per PLAT-2, on Linux, macOS, and Windows. Mode-crate tests take the formats from `Format::all()`, and CI runs them with and without `--all-features`.
- "Blocked" marks an expectation that waits for a gap in the spec to be resolved.
- The storage traits are private, and `erm-record` and `erm-replay` cannot depend on each other. So recorder scenarios read files back with `ir::deserialize`, and loader scenarios write them with `ir::serialize` and `MockFileName`. S-API-5 to S-API-7 chain into Q1.
- Unit and integration scenarios check warnings with a captured `tracing` subscriber. It sees only the test's thread, so a warning from the writer thread needs an E2E check. E2E scenarios check ERM's output, stdout and stderr together.
- E2E scenarios stop ERM with SIGINT on Linux and macOS. On Windows, `Popen.send_signal(SIGINT)` raises and SIGTERM kills ERM without a flush, so they need a helper that sends Ctrl-C to ERM's console alone (`AttachConsole`, then `GenerateConsoleCtrlEvent`).
- Before an integration scenario asserts that a file is absent or written, it sends a request with a valid sentinel id and waits for `sentinel.<ext>`. The writer is first-in, first-out (SAVE-4), so every earlier save is then on disk.
- `INTEGRATION.md` plans the invalid-id and redirect tests as binary tests. S-ID-3, S-ID-4 and S-REDIR-2 cover them in process, because they need no process boundary.

## Prerequisites

The scenarios need these, which `main` does not have yet:

- `Format::all()` in `erm-ir`, listing the compiled-in formats. The mode crates have no `json` feature, so `#[cfg(feature = "json")]` there fails CI with `unexpected_cfgs`, and an exhaustive `match` on `Format` breaks when `erm-ir/json` is on.
- `Exchange` generators in `erm-ir`, behind its `test-support` feature, with `proptest` as an optional dependency, so the mode crates' tests can use them.
- `proptest` and `tracing-subscriber` as dev-dependencies of `erm-record` and `erm-replay`.
- A CI script that snapshots each mode crate's public items (S-ENC-2). `cargo public-api` would be exact, but it needs nightly rustdoc JSON, and the toolchain is pinned to stable.
- The `Location` rewrite (S-REDIR-3), the Windows Ctrl-C helper, and an E2E job outside Nix (S-PLAT-1).

## Exchange and `Id`

### S-EX-1: one exchange, one file
Unit in `erm-record`. Covers EX-1.
- **Given** a recorder on an empty temp dir.
- **When** it saves an exchange with `id` `login` and its writer stops.
- **Then** the directory holds only `login.<ext>`, and `ir::deserialize` reads back that exchange, request and response, with `id` `login`.

### S-ID-1: `Id::parse` accepts exactly the valid ids
Unit in `erm-ir`, property-based. Covers ID-1, ID-2, ID-3, ID-4.
- **Given** generated valid ids (1 to 200 characters of `[a-z0-9_-]`, including near-reserved names such as `con0`, `com10`, `lpt`, `nul_`), and generated invalid values that each break exactly one rule. A non-UTF-8 byte counts as a forbidden character.
- **When** `Id::parse` runs on each.
- **Then** each valid id parses and `as_str` returns it unchanged, and each invalid value fails with the error for the rule it breaks.

### S-ID-2: `Id::parse` reports the first rule broken
Unit in `erm-ir`, parametrized. Covers ID-5.
- **Given** values that break several rules: `""`, `A/`, 201 characters that contain `/`, 201 valid characters, `CON`, and `con`.
- **When** `Id::parse` runs on each.
- **Then** the errors are, in order: empty, forbidden character `A` at index 0, forbidden character, too long, forbidden character `C` at index 0, and reserved name.

### S-ID-3: invalid ids get `400` in both modes
Integration, parametrized over both modes and the Q7 values (uppercase letter, `/`, `con`, empty, 201 characters). Covers ID-7.
- **Given** a recording handler in front of an upstream, and a replaying handler built with `ReplayingState::new` on an empty temp dir.
- **When** each handler gets a request with the value as `x-erm-id`.
- **Then** each answers `400 Bad Request`, and the body names the same rule as `Id::parse`.

### S-ID-4: Recording forwards and saves nothing for an invalid id
Integration. Covers ID-8, EX-3.
- **Given** a recording handler in front of an upstream that counts its requests.
- **When** a request with `x-erm-id: a/b` is sent, then one with `x-erm-id: after`, which serves as the sentinel.
- **Then** the first gets `400` and the second `200`. The upstream counts one request. The directory holds only `after.<ext>`, and `ir::deserialize` reads it back with `id` `after`.

### S-ID-5: file names are distinct and valid on every platform
Unit in `erm-record`, property-based. Covers ID-6, PLAT-1.
- **Given** a recorder on an empty temp dir, and a generated set of distinct valid ids that includes 200-character ids and the near-reserved names from S-ID-1.
- **When** it saves one exchange per id and its writer stops.
- **Then** the directory lists one file per id, and each file reads back with `ir::deserialize` to the exchange saved under its id.

## Modes

### S-MODE-1: the configuration selects the mode and the format
E2E, parametrized over the compiled-in formats. Covers MODE-1, START-1, FMT-2.
- **Given** an upstream and an empty mock dir.
- **When** `erm record --format <format>` records one request and stops, then `erm replay --format <format>` serves the same request on the same dir.
- **Then** the upstream receives one request, and the dir holds `<id>.<ext>` in that format: for JSON, Python's `json` parses it. The replay answers with the recorded response.

### S-MODE-2: Replaying leaves the directory untouched
E2E. Covers MODE-2.
- **Given** a mock dir with exchanges in subdirectories and an unrelated file, and a snapshot of every path, size, and content hash in it.
- **When** `erm replay` starts, answers a matching and an unmatched request, and stops.
- **Then** the dir matches the snapshot, and no `.erm-staging` exists.

### S-MODE-3: Recording ignores existing files
E2E. Covers MODE-3.
- **Given** a mock dir with a truncated `old.<ext>` and a garbage file in a subdirectory.
- **When** `erm record` starts and records `new`.
- **Then** ERM starts, records `new.<ext>`, and leaves both old files byte for byte unchanged.

### S-MODE-4: Recording saves after the response body ends
Integration. Covers MODE-4, SAVE-1.
- **Given** an upstream that streams two chunks and waits on a gate before the second one.
- **When** a client sends a `POST` with a body and `x-erm-id: m4`, and reads the first chunk.
- **Then** with the gate closed, after the sentinel, no `m4.<ext>` exists. Once the gate opens and the body ends, `m4.<ext>` holds the request's method, path, and body bytes, and the response's status and body bytes. Which headers it holds is blocked by the header gap.

### S-MODE-5: the destination path prefixes every request path
Unit in `erm-record`, property-based, beside `upstream_url`, the pure function behind `RecordingState::handle`. Covers MODE-5.
- **Given** generated destination paths (empty, nested, percent-encoded) and request paths.
- **When** `upstream_url` builds the upstream URL.
- **Then** its path is the destination path followed by the request path. A trailing `/` in the destination and a leading `//` in the request path are blocked by the path-join gap. MODE-5 says nothing about queries; S-REDIR-4 checks them under REDIR-5.

### S-MODE-6: Replaying answers with the matched response
Integration. Covers MODE-6, MODE-7.
- **Given** a replaying handler on a temp dir that holds `hit`: status `201`, two `set-cookie` headers, and two body frames.
- **When** a client sends a request with `x-erm-id: hit`, then one with `x-erm-id: miss`.
- **Then** the first response has the recorded status, both `set-cookie` values in order, and the recorded body. The answer to `miss` is blocked by the unmatched-request gap.

### S-MODE-7: Replaying never contacts the upstream
E2E. Covers MODE-8.
- **Given** a recording made through an upstream that keeps running and counts its requests.
- **When** `erm replay` serves every recorded request.
- **Then** every request gets its recorded response, and the upstream's count does not change.

## Storage API

### S-API-1: `save` returns before the write
Unit in `erm-record`. Covers API-1.
- **Given** a recorder, and, on Linux and macOS, a FIFO at `.erm-staging/x.<ext>` that blocks the writer when it opens the file. On Windows, the directory is deleted after the recorder is built.
- **When** `save` is called for `x`.
- **Then** `save` returns `Ok` while the writer is still blocked. On Windows, the write failure arrives afterwards through the writer's failure report. The test then opens the FIFO for reading to release the writer.

### S-API-2: the last save of an `id` wins
Unit in `erm-record`, property-based. Covers API-2, SAVE-4, Q2.
- **Given** a generated sequence of saves over a few ids, with repeats, where each exchange's body holds its position in the sequence.
- **When** a recorder saves them in order and its writer stops.
- **Then** the directory holds one file per distinct id, and each reads back with `ir::deserialize` to the last exchange saved under its id.

### S-API-3: `matches` finds an id or returns `None`
Unit in `erm-replay`, property-based. Covers API-3.
- **Given** a directory written from a generated set of exchanges, and a matcher loaded from it.
- **When** `matches` runs on saved ids and on generated unsaved ids.
- **Then** it returns the saved exchange for each saved id and `None` for each unsaved one.

### S-API-4: `matches` reads only memory
Unit in `erm-replay`. Covers API-4, START-9.
- **Given** a matcher loaded from a temp dir.
- **When** the dir's files are then rewritten, new files are added, and the dir is deleted.
- **Then** `matches` keeps returning the exchanges loaded at startup and never returns the new ones.

### S-API-5: every format round-trips an exchange
Unit in `erm-ir`, property-based. Covers API-5, Q1.
- **Given** generated exchanges with binary and empty body frames, repeated headers in order, every method and status, and non-zero delays.
- **When** `serialize` and then `deserialize` run on each, in each compiled-in format.
- **Then** each result equals the original in every field.

### S-API-6: the recorder writes what it was given
Unit in `erm-record`, property-based. Covers API-5, EX-1, Q1.
- **Given** exchanges from the same `test-support` generators as S-API-5.
- **When** a recorder saves them and its writer stops.
- **Then** each `<id>.<ext>` reads back with `ir::deserialize` to the saved exchange.

### S-API-7: the loader returns what the files hold
Unit in `erm-replay`, property-based. Covers API-5, Q1.
- **Given** exchanges from the same `test-support` generators as S-API-5, written with `ir::serialize` to the files `MockFileName` names.
- **When** a matcher loads the directory.
- **Then** `matches` returns each exchange equal to the original in every field.

### S-API-8: a streamed exchange replays with its timing
E2E. Covers API-5, Q1.
- **Given** an upstream that streams three binary chunks 300 ms apart, with repeated headers.
- **When** `erm record` records the stream and stops, the upstream stops, and `erm replay` serves it.
- **Then** the recorded file holds one frame per chunk, each with a delay of at least 300 ms after the first. The replay client gets the same headers in the same order and the same bytes, and no chunk arrives earlier than its recorded delay.

## Encapsulation and format

### S-ENC-1: the crates keep their dependency boundaries
Build. Covers ENC-1, ENC-2. `just check-workspace` already does this in CI.
- **Given** the workspace.
- **When** `just check-workspace` runs.
- **Then** each storage crate builds alone, and `cargo tree` shows none of the dependencies that ENC-2 forbids.

### S-ENC-2: storage internals stay private
Build. Covers ENC-3.
- **Given** each mode crate's `lib.rs`.
- **When** a CI script lists its public items (`pub mod`, `pub use`, and the `pub` items it defines) and compares them with a snapshot.
- **Then** `erm-record` exposes `run`, `RecordConfig`, `RecordingState`, and the types in their signatures, and `erm-replay` exposes `ReplayingState` and the types in its signatures. Neither has a `pub mod`, so `Recorder`, `FSRecorder`, `Matcher`, and `FSMatcher` stay unreachable.

### S-ENC-3: formats and file names stay in the storage crates
Build. Covers ENC-4, ENC-5, FMT-3, Q8.
- **Given** the source tree, without test code: `#[cfg(test)]` modules and `tests/` directories.
- **When** CI searches it, and builds and tests the workspace with each format feature set.
- **Then** the binary calls no filesystem API and none of `serialize`, `deserialize`, `MockFileName`, or `STAGING_DIR`. `erm-record` and `erm-replay` name no `Format` variant or format crate, and build every file name with `MockFileName`. Every build and test passes.

### S-FMT-1: each format feature compiles in one format
Unit in `erm-ir`, run with and without each format feature. Covers FMT-1, FMT-4.
- **Given** a build of `erm-ir` with a given set of format features.
- **When** the test reads `Format::all()`.
- **Then** it lists RON plus one format per enabled format feature, and `Format`'s `Display` gives each one's extension.

### S-FMT-2: the CLI offers the compiled-in formats
Unit in the binary, run with and without `--all-features`. Covers FMT-2.
- **Given** a build of the binary.
- **When** the CLI parses `--format` with each format name.
- **Then** it accepts exactly the names in `Format::all()`. S-MODE-1 checks that the selected format is the one written.

## Platforms

### S-PLAT-1: everything runs on three platforms
Build. Covers PLAT-1, PLAT-2.
- **Given** the CI matrix. Today Windows only runs `cargo build --workspace --all-targets`, and E2E runs only in the Nix check `process-integration`, on Linux.
- **When** CI runs.
- **Then** the unit, integration, and E2E scenarios run on Linux, macOS, and Windows, with each format feature set. This needs `cargo test --workspace` on macOS and Windows, an E2E job outside Nix that runs the suite against a `cargo build` binary, and the Windows Ctrl-C helper.

## Startup

### S-START-1: Recording creates a missing directory
Unit in `erm-record`. Covers START-2.
- **Given** a path `missing/a/b` under a temp dir.
- **When** a recorder is built on it and saves `x`.
- **Then** the path exists and holds `x.<ext>`.

### S-START-2: Recording empties a stale staging dir
Unit in `erm-record`. Covers START-3.
- **Given** a temp dir with `login.<ext>` and a `.erm-staging` that holds files and a subdirectory.
- **When** a recorder is built on it.
- **Then** `.erm-staging` exists and is empty, and `login.<ext>` is unchanged.

### S-START-3: Replaying loads nested exchanges
Unit in `erm-replay`, property-based. Covers START-4.
- **Given** generated exchanges, each written at a random depth of subdirectories.
- **When** a matcher loads the directory.
- **Then** `matches` returns every exchange.

### S-START-4: Replaying skips the staging dir
Unit in `erm-replay`, parametrized over what the staged file holds: a different exchange, a truncated file, garbage. Covers START-5, Q3.
- **Given** a valid `login.<ext>` and `.erm-staging/login.<ext>`.
- **When** a matcher loads the directory.
- **Then** loading succeeds, and `matches` returns the exchange in `login.<ext>`.

### S-START-5: Replaying skips other extensions
Unit in `erm-replay`. Covers START-6.
- **Given** `a.<ext>`, plus garbage in `notes.txt`, in a file without an extension, and in a file with another format's extension (`.json` for RON, `.ron` for JSON).
- **When** a matcher loads the directory.
- **Then** loading succeeds, and only `a` matches.

### S-START-6: Replaying warns when it has nothing to load
Unit in `erm-replay`, parametrized: missing directory, empty directory, directory with only unrelated files. Covers START-7.
- **Given** the directory.
- **When** a matcher loads it.
- **Then** loading succeeds, a warning is logged, no id matches, and a missing directory is not created.

### S-START-7: Replaying keeps one of two files with the same `id`
Unit in `erm-replay`. Covers START-8.
- **Given** `a/dup.<ext>` and `b/dup.<ext>` holding different exchanges.
- **When** a matcher loads the directory.
- **Then** `matches` returns one of the two exchanges unchanged, and a warning is logged. What the warning names is blocked by the duplicate-id gap.

## Corrupted files

### S-CORR-1: each kind of corruption is reported
Unit in `erm-replay`, parametrized. Covers CORR-1, CORR-2, EX-2.
- **Given** one file per kind: truncated, empty, garbage bytes, a request without a response, an `id` field that breaks the rules, and a valid `a.<ext>` renamed to `b.<ext>`.
- **When** a matcher loads a directory that holds the file.
- **Then** loading fails, and the error names the file and its cause.

### S-CORR-2: every corrupted file is reported, not just the first
Unit in `erm-replay`. Covers CORR-3.
- **Given** a directory with two valid files and three corrupted ones, each of a different kind.
- **When** a matcher loads it.
- **Then** the error lists all three files, each with its cause.

### S-CORR-3: corrupted files stop Replaying before it listens
E2E. Covers CORR-3, CORR-1, Q4.
- **Given** a recording in which one file is truncated and another is renamed to a different valid id.
- **When** `erm replay` starts, while a client polls its port.
- **Then** ERM exits with a non-zero status, its output lists both files with their causes, and the client gets no response before the exit. Polling can miss a short listening window, so this last check is best effort.

## Saving

### S-SAVE-1: a client that leaves mid-body
Integration. Covers SAVE-2.
- **Given** an upstream that streams three chunks behind a gate, and an earlier complete exchange saved as `cut`.
- **When** a client sends `x-erm-id: cut`, reads the first chunk, and disconnects.
- **Then** within a timeout, `cut.<ext>` changes to an exchange with only the first chunk, and a warning names `cut`.

### S-SAVE-2: an upstream that fails mid-body
Integration. Covers SAVE-3.
- **Given** an upstream that sends two chunks, then drops the connection before the declared length.
- **When** a client sends `x-erm-id: broken`.
- **Then** `broken.<ext>` holds the bytes of both chunks, however they split into frames, and a warning names `broken`.

### S-SAVE-3: a save replaces the file instead of writing it in place
Unit in `erm-record`. Covers SAVE-5.
- **Given** a recorder that has saved `x`, and a hard link to `x.<ext>` in the temp dir outside the mock dir.
- **When** the recorder saves a different exchange as `x`, and its writer stops.
- **Then** `x.<ext>` holds the new exchange, and the hard link still holds the old bytes.

### S-SAVE-4: Recording needs no system temp dir
E2E. Covers SAVE-6.
- **Given** `TMPDIR`, `TMP`, and `TEMP` set to a path that does not exist.
- **When** `erm record` records one request and stops.
- **Then** the request succeeds, and the exchange is on disk.

### S-SAVE-5: a failed staged write leaves the previous file intact
Unit in `erm-record`. Covers SAVE-7, SAVE-5.
- **Given** a recorder that has saved `big`, and a directory created at `.erm-staging/big.<ext>` so that the next staged write fails.
- **When** the recorder saves a different exchange as `big`.
- **Then** the writer reports a failure that names `.erm-staging/big.<ext>`, and `big.<ext>` is byte for byte unchanged.

### S-SAVE-6: the writer removes the staging dir when it stops
Unit in `erm-record`. Covers SAVE-8.
- **Given** a recorder that has saved some exchanges.
- **When** its writer stops.
- **Then** the directory holds only the `<id>.<ext>` files, and `.erm-staging` is gone.

### S-SAVE-7: a failed write stops ERM
E2E, parametrized: the mock dir deleted; the mock dir made read-only, on Linux and macOS and not as root; an existing `x.<ext>` held open by `CreateFile` with share mode 0, on Windows. Covers SAVE-9, SAVE-10, SAVE-11, Q5.
- **Given** `erm record` running, after it has recorded `x` once.
- **When** the failure is set up, and a client sends `x-erm-id: x`.
- **Then** ERM's output names `x.<ext>` and the cause, ERM exits with a non-zero status, and a request sent after the exit gets no connection. Whether ERM proxies requests between the failure and the exit is blocked by the write-failure gap.

## Shutdown

### S-SHUT-1: shutdown finishes in-flight requests
E2E, parametrized: SIGINT and SIGTERM on Linux and macOS, Ctrl-C on Windows. Covers SHUT-1, SHUT-2, SHUT-3.
- **Given** an upstream that streams slowly, and one request in flight through `erm record`.
- **When** the signal is sent, and ERM logs that it is shutting down.
- **Then** a new request gets no response, the in-flight request gets its full body, and its exchange is on disk when ERM exits. The exit status is blocked by the shutdown gap.

### S-SHUT-2: shutdown writes every queued exchange
E2E. Covers SHUT-3, Q6.
- **Given** `erm record` in front of an upstream with bodies of several megabytes.
- **When** a client sends 200 requests with distinct ids, and SIGINT follows the last response at once.
- **Then** after ERM exits, all 200 exchanges are on disk, and `erm replay` loads them. The test counts the files just before the signal, and a run that already had 200 is inconclusive and retried with larger bodies.

## Redirects while recording

### S-REDIR-1: `--max-redirects` defaults to 10
Unit in the binary. Covers REDIR-1.
- **Given** `erm record -D <url>` without `--max-redirects`.
- **When** the CLI parses it.
- **Then** the limit is 10.

### S-REDIR-2: ERM follows redirects up to the limit
Integration, parametrized over the limit (0, 1, 3) and the chain length (0 to 4 redirects). The handler comes from `record::run`, the binary's name for `erm_record::run`, with `max_redirects` set to the limit. Covers REDIR-1, REDIR-2.
- **Given** an upstream that chains `302`s from `/a` to the final `200`, and logs each request.
- **When** a client sends `GET /a` and a `POST /a` with a body, each with its own id.
- **Then** within the limit, the client gets the final `200`, and the saved exchange holds it under the request's id. Past the limit, the client gets the `3xx` of the hop after the last one followed, and the upstream logs no later hop. A `POST` that is not followed keeps its body. Which request is saved is blocked by the redirect gap.

### S-REDIR-3: `Location` is rewritten or refused
Unit in `erm-record`, property-based, beside `upstream_url`, through a `Location` rewrite that does not exist yet: no code on `main` rewrites `Location`. Covers REDIR-3, REDIR-5, REDIR-7.
- **Given** generated destinations (scheme, host, port, base path) and `Location` values: relative, absolute, protocol-relative, with `..`, with a query, and outside the destination by scheme, host, port, or path.
- **When** the rewrite runs on each.
- **Then** a target inside the destination becomes the rest of its path plus its query, and `upstream_url` on that result gives the target back. A target outside the destination is an error that names the `Location`. Fragments, a target equal to the base path, and `/api` against `/apiv2` are blocked by the path-prefix gap and left out of the generators.

### S-REDIR-4: a returned redirect is rewritten, saved, and followed
Integration, with a redirect limit of 0. Covers REDIR-3, REDIR-4, REDIR-5, REDIR-6, REDIR-7.
- **Given** an upstream with destination path `/api` that answers `/api/a` with `302` and an absolute `Location` to `/api/b?x=1`, `/api/b` with `200`, and `/api/out` with a `302` to another host.
- **When** a client sends `/a` with `x-erm-id: hop1`, follows the `Location` through ERM with `x-erm-id: hop2`, then sends `/out` with `x-erm-id: out`, then a sentinel.
- **Then** the client gets `Location: /b?x=1`, and `hop1.<ext>` stores it. The upstream receives `/api/b?x=1`, and `hop2.<ext>` holds that hop. `/out` gets `502 Bad Gateway` naming the `Location`, and no `out.<ext>` exists. Following with the same id is blocked by the redirect-hop gap.

### S-REDIR-5: a recorded redirect replays without the destination
E2E. Covers REDIR-4.
- **Given** the redirect flow of S-REDIR-4 recorded through `erm record`, and the upstream stopped.
- **When** `erm replay` serves `hop1`, and the client follows its `Location` with `hop2`.
- **Then** the client gets the `302` with `Location: /b?x=1`, then the recorded `/api/b` response.
