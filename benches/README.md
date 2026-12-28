# Replay timing benchmark

Run `just bench` for measurements or `cargo test --locked --bench replay_timing` for a smoke run.

The benchmark runs every `.ron` file directly in `benches/fixtures/` in filename order.
To add a case, name the file `<id>.ron` using the recording’s ID and include at least two nonempty response frames.

| Fixture | HTTP version | Workload |
| --- | --- | --- |
| `order-json-http1` | HTTP/1.1 | Create an order with a JSON request and response. |
| `inventory-xml-http2` | HTTP/2 | Stream an inventory document as XML. |
| `tile-png-http2` | HTTP/2 | Download a 32 × 32 indexed PNG map tile. |
| `shipment-sse-http1` | HTTP/1.1 | Resume a shipment event stream using `Last-Event-ID`. |
| `stations-csv-http1` | HTTP/1.1 | Export weather readings with quoted fields and missing values. |
| `lookup-dns-http2` | HTTP/2 | Resolve an A record with a binary DNS over HTTPS POST. |
| `archive-range-http1` | HTTP/1.1 | Fetch two disjoint byte ranges in a multipart 206 response. |
| `captions-vtt-http2` | HTTP/2 | Stream multilingual WebVTT captions in bursts. |
| `retired-html-http1` | HTTP/1.1 | Serve a 410 HTML page for a retired documentation link. |
| `calendar-ics-http2` | HTTP/2 | Submit a form and receive an iCalendar event. |
| `queue-throttle-http1` | HTTP/1.1 | Reject a DELETE with 429 and a retry interval. |
| `theme-css-http2` | HTTP/2 | Replace a stylesheet with a conditional PUT and return its new ETag. |
| `sensor-cbor-http2` | HTTP/2 | Update a thermostat with a binary CBOR PATCH and receive its state. |
| `scrape-metrics-http1` | HTTP/1.1 | Scrape Prometheus counters and gauges across short and long gaps. |

The fixtures are hand-authored RON recordings with deterministic delays and unequal frame sizes.
Each result reports the mean absolute error between observed and recorded gaps. A frame arrives
when the client receives its final byte. The first frame establishes the starting point.
