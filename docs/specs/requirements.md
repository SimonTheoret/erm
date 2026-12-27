# Storage requirements

Testable requirements derived from [the storage spec](spec.md). The source column cites the spec sections, plus the §10 quality scenario when one checks the requirement. Update this list when the spec changes.

## Exchange and `Id`

| ID | Requirement | Source |
|---|---|---|
| EX-1 | An exchange holds one request and its response, saved together in one file. | §1.1, §3, §12 |
| EX-2 | Storage never returns a request without its response. | §1.2 |
| EX-3 | An exchange's `id` is the value of its request's `x-erm-id` header. Storage saves the `id` with the exchange. | §1.1 |
| ID-1 | `Id::parse` rejects an empty value. | §8, Q7 |
| ID-2 | `Id::parse` rejects any character other than lowercase ASCII letters, digits, `-`, and `_`. | §8, Q7 |
| ID-3 | `Id::parse` rejects a value longer than 200 characters. | §8, Q7 |
| ID-4 | `Id::parse` rejects `con`, `prn`, `aux`, `nul`, `com0` to `com9`, and `lpt0` to `lpt9`. | §8, Q7 |
| ID-5 | `Id::parse` checks ID-1 to ID-4 in that order, and its error names the first rule the value breaks. | §8 |
| ID-6 | Distinct valid `id`s give distinct file names, each valid on Linux, macOS, and Windows. | §2, §8 |
| ID-7 | In both modes, ERM checks each request's `x-erm-id` with `Id::parse`. On an error, it answers `400 Bad Request` with a message that names the first rule broken. | §8 |
| ID-8 | In Recording, a request with an invalid `x-erm-id` is not forwarded to the upstream, and nothing is saved. | §8 |

## Modes

| ID | Requirement | Source |
|---|---|---|
| MODE-1 | ERM runs in one mode, Recording or Replaying, that the configuration selects. | §1.1, §3 |
| MODE-2 | Replaying never writes to the directory. | §4 |
| MODE-3 | Recording never loads exchanges from the directory. | §4 |
| MODE-4 | In Recording, `RecordingState::handle` proxies the request to the upstream, then calls `Recorder::save` with the exchange. | §3 |
| MODE-5 | In Recording, ERM puts the destination's path in front of every request path. | §12 |
| MODE-6 | In Replaying, `ReplayingState::handle` calls `Matcher::matches` with the request's `id`. | §3 |
| MODE-7 | In Replaying, ERM answers each request with the response of the exchange that `matches` returns. | §12 |
| MODE-8 | Replaying never contacts the upstream. | §12 |

## Storage API

| ID | Requirement | Source |
|---|---|---|
| API-1 | `Recorder::save(exchange)` queues the exchange for the filesystem storage and returns without waiting for the write. | §1.1, §6 |
| API-2 | Saving an `id` again replaces the earlier exchange: one file holds the `id`, and Replaying returns the latest exchange. | §1.1, §8, Q2 |
| API-3 | `Matcher::matches(id)` returns the exchange with this `id` from the in-memory storage, or `None` if there is none. | §1.1 |
| API-4 | `matches` never touches the disk. | §4 |
| API-5 | The exchange that `matches` returns equals the saved one in every field, including body bytes, frame order, repeated headers, and the delay before each body frame. | §1.2, Q1 |

## Encapsulation and format

| ID | Requirement | Source |
|---|---|---|
| ENC-1 | Storage code is Rust and lives in three crates: `erm-ir`, `erm-record`, and `erm-replay`. | §2, §12 |
| ENC-2 | `erm-ir` depends on neither mode crate, nor on `axum` or `reqwest`. The mode crates do not depend on each other or on `axum`, and `erm-replay` does not depend on `reqwest`. | §2, §4 |
| ENC-3 | `Recorder`, `Matcher`, and their implementations are private to their crates. Each mode crate exposes one entry point for startup, one request handler, and the types in their signatures. | §1.1, §2, §5 |
| ENC-4 | Outside its tests, the binary never builds file names, reads or writes exchange files, or serializes exchanges. | §1.2 |
| ENC-5 | Both mode crates name files with `erm-ir`'s `MockFileName` and `STAGING_DIR`. | §4, §5 |
| FMT-1 | `erm-ir` always compiles in RON, and each of its format features compiles in one more format. | §2, §12 |
| FMT-2 | The configuration selects which compiled-in format the filesystem storage reads and writes. `<ext>` below is that format's extension. | §2, §8 |
| FMT-3 | Changing the selected format, or the set of compiled-in format features, changes no code. Outside their tests, `erm-record` and `erm-replay` name no format, and only `erm-ir` and the binary's configuration do. | §1.2, §2, Q8 |
| FMT-4 | `erm-ir`'s `serialize` and `deserialize` convert an exchange in a `Format`, and `Format`'s `Display` names the file extension. Each format feature adds one variant. | §5 |

## Platforms

| ID | Requirement | Source |
|---|---|---|
| PLAT-1 | Storage runs on Linux, macOS, and Windows. | §2 |
| PLAT-2 | Every quality scenario, Q1 to Q8, passes on all three platforms with every compiled-in format. | §10 |

## Startup

| ID | Requirement | Source |
|---|---|---|
| START-1 | At startup, ERM reads the directory, format, and mode from the configuration, then calls `erm_record::run` or `ReplayingState::new`. | §3 |
| START-2 | Recording creates the directory if it is missing. | §6 |
| START-3 | Recording replaces the staging dir `.erm-staging` in the directory with an empty one. | §6, §8 |
| START-4 | Replaying loads every `<id>.<ext>` file in the directory and its subdirectories into the in-memory storage at startup. | §1.1, §4, §5, §6 |
| START-5 | Loading skips the staging dir `.erm-staging`. | §6, §8, Q3 |
| START-6 | Loading skips files with an extension other than `<ext>`. | §6 |
| START-7 | If the directory is missing or holds no exchanges, Replaying logs a warning and starts with no exchanges. | §6 |
| START-8 | If two files hold the same `id`, Replaying keeps one and logs a warning that names it. | §6 |
| START-9 | Nothing writes to the in-memory storage after startup. | §5 |

## Corrupted files

| ID | Requirement | Source |
|---|---|---|
| CORR-1 | A file is corrupted if it does not parse in the selected format, if the `id` it holds breaks the `Id` rules, or if its name does not match that `id`. | §5, §8, Q4 |
| CORR-2 | Replaying reports an empty file as corrupted. | §11 |
| CORR-3 | At startup, Replaying checks every file, prints each corrupted file with its cause, then exits with a non-zero status before it accepts connections. | §4, §5, §8, Q4 |

## Saving

| ID | Requirement | Source |
|---|---|---|
| SAVE-1 | ERM calls `save` once the response body is sent or dropped. | §6 |
| SAVE-2 | When the client disconnects mid-body, ERM saves the exchange with the frames received and logs a warning that names it. | §6, §11 |
| SAVE-3 | When the upstream fails mid-body, ERM saves the exchange with the frames received and logs a warning that names it. | §6, §11 |
| SAVE-4 | One writer thread writes the queued exchanges one at a time, in the order `save` queued them. | §4, §5 |
| SAVE-5 | The writer writes `.erm-staging/<id>.<ext>`, then renames it to `<id>.<ext>` in the directory. | §6, §8 |
| SAVE-6 | The staging dir is inside the directory, so the rename never crosses filesystems and ERM needs no system temp dir. | §8 |
| SAVE-7 | A crash during a write leaves the previous `<id>.<ext>` intact. | §4, §8, Q3 |
| SAVE-8 | Recording removes the staging dir when its writer stops. | §8 |
| SAVE-9 | If a write fails, ERM prints an error that names the file and the cause. | §6, §8, §11, Q5 |
| SAVE-10 | If a write fails, ERM exits with a non-zero status. | §4, §6, §8, Q5 |
| SAVE-11 | ERM never keeps proxying without recording. | §8 |

## Shutdown

| ID | Requirement | Source |
|---|---|---|
| SHUT-1 | On Ctrl-C, or SIGTERM on Linux and macOS, ERM stops accepting connections. | §6 |
| SHUT-2 | It then finishes in-flight requests. | §6 |
| SHUT-3 | It writes every queued exchange to disk before it exits. | §6, Q6 |

## Redirects while recording

| ID | Requirement | Source |
|---|---|---|
| REDIR-1 | ERM follows at most `--max-redirects` redirects itself, 10 by default, and records the final response under the request's `id`. | §8 |
| REDIR-2 | At that limit, or with `--max-redirects 0`, ERM returns the `3xx` to the client. | §8, §11 |
| REDIR-3 | When ERM returns a `3xx` whose `Location`, resolved against the URL ERM called, has the destination's scheme, host, and port and a path under the destination's path, the client gets `Location` set to the rest of the path and the query. | §8 |
| REDIR-4 | ERM saves that response with the replaced `Location`, so replaying needs no destination. | §8 |
| REDIR-5 | The client's next request, sent to the replaced `Location` through ERM, reaches the same target. | §8 |
| REDIR-6 | When the client follows a returned `3xx` through ERM, ERM records each hop. | §8 |
| REDIR-7 | If the resolved target is outside the destination, ERM answers `502 Bad Gateway` with a message that names the `Location`, and saves nothing. | §8 |

## Assumptions

- All exchanges fit in memory. (§2)
- When recording, the directory is on a local, writable filesystem. (§2)
- One ERM process runs per directory. (§11)

## Known limitations

- Storage does not call `fsync`, so a power loss or an OS crash can lose a recent write or leave its file empty. (§8, §11)
- Replaying serves a truncated exchange as a complete response. (§11)
- On Windows, a program that holds `<id>.<ext>` open makes the rename fail, and ERM exits (SAVE-9, SAVE-10). (§11)

## Gaps in the spec

Contradictions:

- SAVE-11 conflicts with API-1: `save` returns before the write, so requests answered while a doomed write is queued are proxied but never recorded. Nothing says what happens to the rest of the queue or to in-flight requests after a failure.
- REDIR-6 conflicts with §11: a client that follows the replaced `Location` resends the same `x-erm-id`, so the next hop replaces the `3xx` exchange instead of adding one.
- §6 says both modes skip the staging dir and search recursively, but Recording reads no files and writes into the staging dir.
- §12 says Recording saves "each exchange", but ID-8 and REDIR-7 save nothing.

Unspecified:

- What Replaying answers when `matches` returns `None`.
- Which headers the saved exchange holds: the request as the client sent it or as the upstream received it, and the response as the upstream sent it or as the client received it.
- How the destination path and the request path join when the destination ends with `/` or the request path starts with `//`.
- Whether "prints" and "logs" mean stdout or stderr.
- What either mode does with a request that has no `x-erm-id` header (§8's "empty value" may cover it), or with a repeated one.
- Which file Replaying keeps for a duplicate `id` (START-8), and whether the warning names the kept file, the dropped one, or the `id`.
- What saving does to a file with the same `id` in a subdirectory: API-2 says one file holds the `id`, but SAVE-5 writes only at the top level.
- Whether "name" in CORR-1 is the basename or the path relative to the directory, and whether a `.erm-staging` dir inside a subdirectory is skipped.
- Whether an unreadable file (I/O or permission error) counts as corrupted.
- What a `3xx` without a valid `Location`, such as `304 Not Modified`, does under REDIR-3 and REDIR-7.
- Whether "under the destination's path" is a string prefix or a path-segment prefix (`/api` against `/apiv2`).
- Whether redirects that ERM follows itself must stay inside the destination, and which request REDIR-1 records: the original or the last hop's.
- Whether ERM forwards the request's query to the upstream. REDIR-3 assumes it does.
- What ERM forwards and saves when the client cuts the request body short.
- Whether the staging dir is removed when the writer stops after a failed write.
- How long shutdown waits for a long-lived stream, which exit status it returns, and what replaces SIGTERM on Windows.
- How long the full path may get: the directory, `.erm-staging/`, a 200-character `id`, and the extension can exceed limits of Windows tools other than Rust's standard library.
