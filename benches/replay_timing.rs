//! How far apart a client receives replayed body frames, compared with each frame's recorded gap
//! (`tslf`). Criterion reports the mean deviation per frame, not the request's run time.

use std::{
    net::TcpListener,
    path::Path,
    process::{Child, Command, Stdio},
    time::{Duration, Instant},
};

use criterion::{BenchmarkId, Criterion, SamplingMode, criterion_group, criterion_main};
use http::{HeaderMap, Version, header::CONTENT_TYPE};
use ir::{ERM_HEADER_NAME, Exchange, Format, VersionIR, deserialize, sanitize_headers};
use reqwest::{Client, Request};
use tokio::runtime::Runtime;

const STARTUP_TIMEOUT: Duration = Duration::from_secs(10);
const STARTUP_POLL: Duration = Duration::from_millis(20);

/// A recording and the byte offsets at which its response frames complete.
struct ReplayCase {
    exchange: Exchange,
    body: Vec<u8>,
    frame_ends: Vec<usize>,
}

impl ReplayCase {
    fn load_all(dir: &Path) -> Vec<Self> {
        let entries = std::fs::read_dir(dir)
            .unwrap_or_else(|err| panic!("read fixture directory {}: {err}", dir.display()));
        let mut paths = Vec::new();
        for entry in entries {
            let entry = entry.expect("read fixture directory entry");
            let path = entry.path();
            if path.extension().is_some_and(|ext| ext == "ron")
                && entry.file_type().expect("read fixture file type").is_file()
            {
                paths.push(path);
            }
        }
        assert!(!paths.is_empty(), "no RON fixtures in {}", dir.display());
        paths.sort_unstable();
        paths.iter().map(|path| Self::load(path)).collect()
    }

    fn load(path: &Path) -> Self {
        let data = std::fs::read(path)
            .unwrap_or_else(|err| panic!("read benchmark fixture {}: {err}", path.display()));
        let exchange = deserialize(&data, Format::Ron)
            .unwrap_or_else(|err| panic!("load benchmark fixture {}: {err}", path.display()));
        let id = exchange.give_id().as_str();
        let frames = &exchange.response.body;
        assert!(frames.len() >= 2, "{id} needs at least two response frames");
        let mut body = Vec::new();
        let mut frame_ends = Vec::with_capacity(frames.len());
        for frame in frames {
            assert!(
                !frame.content.as_ref().is_empty(),
                "{id} has an empty frame"
            );
            body.extend_from_slice(frame.content.as_ref());
            frame_ends.push(body.len());
        }
        Self {
            exchange,
            body,
            frame_ends,
        }
    }

    fn build_request(&self, client: &Client, url: &str) -> Request {
        let request = &self.exchange.request;
        let target = request.parts.uri.path_and_query().expect("request target");
        let mut headers = HeaderMap::from(request.parts.headers.clone());
        sanitize_headers(&mut headers);
        client
            .request(
                request.parts.method.clone().into(),
                format!("{url}{target}"),
            )
            .headers(headers)
            .header(ERM_HEADER_NAME, self.exchange.give_id().as_str())
            .body(bytes::Bytes::from(request.body.clone()))
            .build()
            .expect("benchmark request")
    }
}

/// An `erm replay` process serving a mock dir on a free port. Killed on drop.
struct ReplayServer {
    process: Child,
    url: String,
}

impl ReplayServer {
    fn start(mock_dir: &Path, runtime: &Runtime, client: &Client) -> Self {
        // erm listens on every interface, so the port must be free on all of them.
        let port = TcpListener::bind("0.0.0.0:0")
            .and_then(|listener| listener.local_addr())
            .expect("a free port")
            .port();
        let process = Command::new(env!("CARGO_BIN_EXE_erm"))
            .arg("replay")
            .arg("--mock-dir")
            .arg(mock_dir)
            .arg("--port")
            .arg(port.to_string())
            .arg("--format")
            .arg(Format::Ron.to_string())
            .stdout(Stdio::null())
            .spawn()
            .expect("erm starts");
        let mut server = Self {
            process,
            url: format!("http://127.0.0.1:{port}"),
        };
        runtime.block_on(server.wait_until_healthy(client));
        server
    }

    async fn wait_until_healthy(&mut self, client: &Client) {
        let deadline = Instant::now() + STARTUP_TIMEOUT;
        let health = format!("{}/__health", self.url);
        while Instant::now() < deadline {
            if let Some(status) = self.process.try_wait().expect("erm status") {
                panic!("erm replay exited during startup: {status}");
            }
            if client
                .get(&health)
                .send()
                .await
                .is_ok_and(|response| response.status().is_success())
            {
                return;
            }
            tokio::time::sleep(STARTUP_POLL).await;
        }
        panic!("erm replay was not healthy after {STARTUP_TIMEOUT:?}");
    }
}

impl Drop for ReplayServer {
    fn drop(&mut self) {
        let _ = self.process.kill();
        let _ = self.process.wait();
    }
}

/// Replays a fixture once and returns the mean `|gap − recorded gap|` between its frames.
/// Frame `i` arrives with the chunk that completes its bytes, so coalesced frames count as gap 0.
async fn measure_gap_deviation(
    client: &Client,
    request: &Request,
    case: &ReplayCase,
    expected_headers: &HeaderMap,
) -> Duration {
    let mut response = client
        .execute(request.try_clone().expect("buffered benchmark request"))
        .await
        .expect("replayed response");
    let expected = &case.exchange.response;
    assert_eq!(
        response.status(),
        http::StatusCode::from(expected.parts.status)
    );
    assert_eq!(response.version(), Version::from(expected.parts.version));
    assert_eq!(
        response.headers().get(CONTENT_TYPE),
        expected_headers.get(CONTENT_TYPE)
    );

    let mut arrivals = Vec::with_capacity(case.frame_ends.len());
    let mut frame_ends = case.frame_ends.iter().peekable();
    let mut received = 0;
    while let Some(chunk) = response.chunk().await.expect("replayed body") {
        let now = Instant::now();
        let end = received + chunk.len();
        assert_eq!(
            case.body.get(received..end),
            Some(chunk.as_ref()),
            "replayed body bytes"
        );
        received = end;
        while frame_ends.next_if(|&&end| end <= received).is_some() {
            arrivals.push(now);
        }
    }
    assert_eq!(received, case.body.len(), "replayed body length");
    assert_eq!(arrivals.len(), expected.body.len(), "replayed frame count");
    let deviation: Duration = arrivals
        .windows(2)
        .zip(&expected.body[1..])
        .map(|(pair, frame)| (pair[1] - pair[0]).abs_diff(frame.tslf))
        .sum();
    deviation / u32::try_from(expected.body.len() - 1).expect("few frames")
}

fn bench_frame_gap(criterion: &mut Criterion) {
    let runtime = tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .build()
        .expect("tokio runtime");
    let http1 = Client::builder()
        .http1_only()
        .no_proxy()
        .build()
        .expect("HTTP/1.1 client");
    let http2 = Client::builder()
        .http2_prior_knowledge()
        .no_proxy()
        .build()
        .expect("HTTP/2 client");
    let mock_dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("benches/fixtures");
    let cases = ReplayCase::load_all(&mock_dir);
    let server = ReplayServer::start(&mock_dir, &runtime, &http1);

    let mut group = criterion.benchmark_group("replay_timing");
    group
        .sampling_mode(SamplingMode::Flat)
        .sample_size(100)
        .warm_up_time(Duration::from_secs(5))
        .measurement_time(Duration::from_secs(60))
        .noise_threshold(0.10)
        .significance_level(0.01);
    for case in &cases {
        let client = match case.exchange.request.parts.version {
            VersionIR::Http11 => &http1,
            VersionIR::Http2 => &http2,
            version => panic!("unsupported benchmark request version: {version:?}"),
        };
        let request = case.build_request(client, &server.url);
        let expected_headers = HeaderMap::from(case.exchange.response.parts.headers.clone());
        let id = BenchmarkId::new("frame_gap", case.exchange.give_id().as_str());
        group.bench_with_input(id, case, |bencher, case| {
            bencher.iter_custom(|requests| {
                runtime.block_on(async {
                    let mut total = Duration::ZERO;
                    for _ in 0..requests {
                        total +=
                            measure_gap_deviation(client, &request, case, &expected_headers).await;
                    }
                    total
                })
            });
        });
    }
    group.finish();
}

criterion_group!(benches, bench_frame_gap);
criterion_main!(benches);
