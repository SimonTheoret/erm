# Replay timing benchmark

Run `just bench` for measurements or `cargo test --locked --bench replay_timing` for a smoke run.

| Fixture | HTTP version | Workload |
| --- | --- | --- |
| `order-json-http1` | HTTP/1.1 | Create an order with a JSON request and response. |
| `inventory-xml-http2` | HTTP/2 | Stream an inventory document as XML. |
| `tile-png-http2` | HTTP/2 | Download a 32 × 32 indexed PNG map tile. |
| `shipment-sse-http1` | HTTP/1.1 | Resume a shipment event stream using `Last-Event-ID`. |

The fixtures are hand-authored RON recordings with deterministic delays and unequal frame sizes.
Each result reports the mean absolute error between observed and recorded gaps. A frame arrives
when the client receives its final byte. The first frame establishes the starting point.
