window.BENCHMARK_DATA = {
  "lastUpdate": 1798756431714,
  "repoUrl": "https://github.com/SimonTheoret/erm",
  "entries": {
    "Replay timing": [
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "7859d4c4b5cd832ef432230d6589ed2f0b67a5bb",
          "message": "Merge pull request #76 from SimonTheoret/ci/github-action-benchmark\n\nci: fail pull requests that slow down replay timing",
          "timestamp": "2026-12-27T21:51:22-05:00",
          "tree_id": "3e03f17ea52f1e191f9a576771f3f9e1666036d8",
          "url": "https://github.com/SimonTheoret/erm/commit/7859d4c4b5cd832ef432230d6589ed2f0b67a5bb"
        },
        "date": 1798426588877,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/1ms",
            "value": 1069238,
            "range": "± 8952",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/10ms",
            "value": 1092158,
            "range": "± 22653",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "7cb8810538064573e72a4778ff86098d95dd9527",
          "message": "Merge pull request #78 from SimonTheoret/ci/cargo-deny\n\nci: check dependencies with cargo-deny",
          "timestamp": "2026-12-27T21:52:43-05:00",
          "tree_id": "aa3eb79a78a517cca7c1b1495bc9cdac8cdd25ef",
          "url": "https://github.com/SimonTheoret/erm/commit/7cb8810538064573e72a4778ff86098d95dd9527"
        },
        "date": 1798427021586,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/1ms",
            "value": 1065474,
            "range": "± 8211",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/10ms",
            "value": 1094647,
            "range": "± 27514",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "402fb0cf884601beae1815160f1cc3c0cec1428c",
          "message": "Merge pull request #79 from SimonTheoret/ci/cancel-outdated-runs\n\nci: cancel outdated workflow runs",
          "timestamp": "2026-12-27T21:53:43-05:00",
          "tree_id": "1fdf296efde08d22815eb68b52827e1cacc14736",
          "url": "https://github.com/SimonTheoret/erm/commit/402fb0cf884601beae1815160f1cc3c0cec1428c"
        },
        "date": 1798427053844,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/1ms",
            "value": 1062610,
            "range": "± 6797",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/10ms",
            "value": 1098036,
            "range": "± 22889",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "f61ad262ca93313617deec843ea94bdaea058ced",
          "message": "Merge pull request #81 from SimonTheoret/ci-speed/small-shells-and-caches\n\nci: use small dev shells and caches written only on main",
          "timestamp": "2026-12-27T23:29:16-05:00",
          "tree_id": "523520ab3d952e5078a9f3047d2900e2c377730b",
          "url": "https://github.com/SimonTheoret/erm/commit/f61ad262ca93313617deec843ea94bdaea058ced"
        },
        "date": 1798432422666,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/1ms",
            "value": 1072044,
            "range": "± 6789",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/10ms",
            "value": 1076535,
            "range": "± 22799",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "7750a4c3ee5f56742f011908cf065f5d96cfd3ce",
          "message": "Merge pull request #82 from SimonTheoret/ci-speed/lean-nix-package\n\nbuild(nix): build the ERM packages with fewer inputs",
          "timestamp": "2026-12-27T23:43:21-05:00",
          "tree_id": "6d6d7028c9d9708c8d5ea46b6e01b0cddd4be00d",
          "url": "https://github.com/SimonTheoret/erm/commit/7750a4c3ee5f56742f011908cf065f5d96cfd3ce"
        },
        "date": 1798433279618,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/1ms",
            "value": 1082501,
            "range": "± 8387",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/10ms",
            "value": 1098635,
            "range": "± 24522",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "5d25c0f61427151ce9889f1df737c03fe672e94d",
          "message": "Merge pull request #83 from SimonTheoret/ci-speed/dependency-cache\n\nci: cache the compiled dependencies of the Nix packages",
          "timestamp": "2026-12-28T00:09:52-05:00",
          "tree_id": "37295a2ccccb3828b5ed262d01625a0269653198",
          "url": "https://github.com/SimonTheoret/erm/commit/5d25c0f61427151ce9889f1df737c03fe672e94d"
        },
        "date": 1798434901656,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/1ms",
            "value": 1068133,
            "range": "± 8637",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/10ms",
            "value": 1097058,
            "range": "± 25042",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "c8e9787ed6d37b6d48f809c7b47220cb4f6565b6",
          "message": "Merge pull request #84 from SimonTheoret/ci-speed/windows-cache\n\nci: shrink the Windows build cache",
          "timestamp": "2026-12-28T00:11:34-05:00",
          "tree_id": "81c16749b058b58e310794cc70ee67c3633dfcb7",
          "url": "https://github.com/SimonTheoret/erm/commit/c8e9787ed6d37b6d48f809c7b47220cb4f6565b6"
        },
        "date": 1798434983404,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/1ms",
            "value": 1062819,
            "range": "± 6944",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/10ms",
            "value": 1112193,
            "range": "± 29348",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "cb1920b8a8e028e6ff7269058c4cf318332cc887",
          "message": "Merge pull request #85 from SimonTheoret/ci-speed/parallel-jobs\n\nci: run package, image and integration jobs in parallel",
          "timestamp": "2026-12-28T00:12:12-05:00",
          "tree_id": "a47487a9336e2b82502dab4ee36e3b686c8985d8",
          "url": "https://github.com/SimonTheoret/erm/commit/cb1920b8a8e028e6ff7269058c4cf318332cc887"
        },
        "date": 1798435047374,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/1ms",
            "value": 1067541,
            "range": "± 7250",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/10ms",
            "value": 1082755,
            "range": "± 20489",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "cf043a3d697531cced4ecd4a2ace7cca6aefe3f3",
          "message": "Merge pull request #80 from SimonTheoret/bench/realistic-replay-mocks\n\nbench: replay realistic HTTP fixtures",
          "timestamp": "2026-12-28T00:19:13-05:00",
          "tree_id": "e3fc94d197df3f9842881e692e7d72f16b9fac20",
          "url": "https://github.com/SimonTheoret/erm/commit/cf043a3d697531cced4ecd4a2ace7cca6aefe3f3"
        },
        "date": 1798436362676,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/archive-range-http1",
            "value": 1087691,
            "range": "± 23662",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/calendar-ics-http2",
            "value": 1073332,
            "range": "± 18853",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/captions-vtt-http2",
            "value": 1104435,
            "range": "± 32322",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/inventory-xml-http2",
            "value": 1075858,
            "range": "± 38355",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/lookup-dns-http2",
            "value": 1077243,
            "range": "± 11103",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/order-json-http1",
            "value": 1088295,
            "range": "± 24868",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/queue-throttle-http1",
            "value": 1097215,
            "range": "± 23900",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/retired-html-http1",
            "value": 1080817,
            "range": "± 20920",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/scrape-metrics-http1",
            "value": 1073335,
            "range": "± 17110",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/sensor-cbor-http2",
            "value": 1071306,
            "range": "± 11580",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/shipment-sse-http1",
            "value": 1111601,
            "range": "± 61447",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/stations-csv-http1",
            "value": 1081629,
            "range": "± 18743",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/theme-css-http2",
            "value": 1076518,
            "range": "± 15112",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/tile-png-http2",
            "value": 1083795,
            "range": "± 21632",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "a70fb838f438c32839d86d1fad528385491b0544",
          "message": "Merge pull request #86 from SimonTheoret/ci-speed/package-tests-without-lto\n\nci: use a dedicated Cargo profile for workspace checks and builds",
          "timestamp": "2026-12-28T00:28:45-05:00",
          "tree_id": "00aa5387c350a514a41c6918aabbdabad12dd2be",
          "url": "https://github.com/SimonTheoret/erm/commit/a70fb838f438c32839d86d1fad528385491b0544"
        },
        "date": 1798436853116,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/archive-range-http1",
            "value": 1095073,
            "range": "± 32509",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/calendar-ics-http2",
            "value": 1092022,
            "range": "± 23221",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/captions-vtt-http2",
            "value": 1120562,
            "range": "± 35344",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/inventory-xml-http2",
            "value": 1102581,
            "range": "± 38839",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/lookup-dns-http2",
            "value": 1065427,
            "range": "± 13506",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/order-json-http1",
            "value": 1096864,
            "range": "± 25631",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/queue-throttle-http1",
            "value": 1147525,
            "range": "± 43321",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/retired-html-http1",
            "value": 1102525,
            "range": "± 24285",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/scrape-metrics-http1",
            "value": 1081558,
            "range": "± 12688",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/sensor-cbor-http2",
            "value": 1067976,
            "range": "± 13610",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/shipment-sse-http1",
            "value": 1097465,
            "range": "± 53560",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/stations-csv-http1",
            "value": 1103338,
            "range": "± 20413",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/theme-css-http2",
            "value": 1083555,
            "range": "± 16355",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/tile-png-http2",
            "value": 1097183,
            "range": "± 22738",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "853cca184509a1ee879c17c206b01c3602d53141",
          "message": "Merge pull request #87 from SimonTheoret/ci/flake-checks\n\nbuild(nix): expose reproducible CI checks and split the flake into modules",
          "timestamp": "2026-12-30T20:22:21-05:00",
          "tree_id": "d4424ee15b072f80044f6fff986426fc461184ab",
          "url": "https://github.com/SimonTheoret/erm/commit/853cca184509a1ee879c17c206b01c3602d53141"
        },
        "date": 1798681265739,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/archive-range-http1",
            "value": 1086907,
            "range": "± 23665",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/calendar-ics-http2",
            "value": 1100910,
            "range": "± 22939",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/captions-vtt-http2",
            "value": 1113917,
            "range": "± 32185",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/inventory-xml-http2",
            "value": 1096266,
            "range": "± 31262",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/lookup-dns-http2",
            "value": 1109372,
            "range": "± 15009",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/order-json-http1",
            "value": 1115791,
            "range": "± 23880",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/queue-throttle-http1",
            "value": 1134270,
            "range": "± 29498",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/retired-html-http1",
            "value": 1112533,
            "range": "± 29941",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/scrape-metrics-http1",
            "value": 1102959,
            "range": "± 16367",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/sensor-cbor-http2",
            "value": 1103552,
            "range": "± 17039",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/shipment-sse-http1",
            "value": 1127412,
            "range": "± 59168",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/stations-csv-http1",
            "value": 1102989,
            "range": "± 24250",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/theme-css-http2",
            "value": 1100897,
            "range": "± 22806",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/tile-png-http2",
            "value": 1126613,
            "range": "± 20394",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "615d8f3e99dd2cf9908d715f620cc2fdfc5225c6",
          "message": "Merge pull request #88 from SimonTheoret/ci/parallel-nix-jobs\n\nci: reuse Linux packages and run reproducible checks through Nix",
          "timestamp": "2026-12-31T13:49:19-05:00",
          "tree_id": "eb6d9935ed96405f20abf535ffe3fcdf505a090a",
          "url": "https://github.com/SimonTheoret/erm/commit/615d8f3e99dd2cf9908d715f620cc2fdfc5225c6"
        },
        "date": 1798744114325,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/archive-range-http1",
            "value": 1086778,
            "range": "± 25410",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/calendar-ics-http2",
            "value": 1064803,
            "range": "± 19035",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/captions-vtt-http2",
            "value": 1111968,
            "range": "± 37171",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/inventory-xml-http2",
            "value": 1085532,
            "range": "± 31830",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/lookup-dns-http2",
            "value": 1066318,
            "range": "± 14462",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/order-json-http1",
            "value": 1086040,
            "range": "± 28922",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/queue-throttle-http1",
            "value": 1090871,
            "range": "± 34241",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/retired-html-http1",
            "value": 1080150,
            "range": "± 22762",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/scrape-metrics-http1",
            "value": 1077197,
            "range": "± 17297",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/sensor-cbor-http2",
            "value": 1061513,
            "range": "± 16788",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/shipment-sse-http1",
            "value": 1084698,
            "range": "± 53939",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/stations-csv-http1",
            "value": 1082486,
            "range": "± 18609",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/theme-css-http2",
            "value": 1064832,
            "range": "± 16313",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/tile-png-http2",
            "value": 1076312,
            "range": "± 22480",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "64f5036e38bcf947127af50e348cd783818b20a0",
          "message": "Merge pull request #89 from SimonTheoret/ci/cache-check-inputs\n\nci: cache Nix inputs for tests and Clippy and report build times",
          "timestamp": "2026-12-31T14:03:58-05:00",
          "tree_id": "b05863f129d2c05ba9decc13a73c786572a748d0",
          "url": "https://github.com/SimonTheoret/erm/commit/64f5036e38bcf947127af50e348cd783818b20a0"
        },
        "date": 1798744958772,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/archive-range-http1",
            "value": 1085515,
            "range": "± 24242",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/calendar-ics-http2",
            "value": 1081036,
            "range": "± 19972",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/captions-vtt-http2",
            "value": 1098288,
            "range": "± 43824",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/inventory-xml-http2",
            "value": 1091455,
            "range": "± 27469",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/lookup-dns-http2",
            "value": 1065308,
            "range": "± 10807",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/order-json-http1",
            "value": 1089889,
            "range": "± 22827",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/queue-throttle-http1",
            "value": 1122751,
            "range": "± 32897",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/retired-html-http1",
            "value": 1094865,
            "range": "± 23968",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/scrape-metrics-http1",
            "value": 1076484,
            "range": "± 14803",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/sensor-cbor-http2",
            "value": 1064289,
            "range": "± 13289",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/shipment-sse-http1",
            "value": 1076478,
            "range": "± 62668",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/stations-csv-http1",
            "value": 1080566,
            "range": "± 19460",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/theme-css-http2",
            "value": 1076218,
            "range": "± 17659",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/tile-png-http2",
            "value": 1085520,
            "range": "± 22677",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "fdf55f72a82df061453b6daa08b92cd12098a60a",
          "message": "Merge pull request #95 from SimonTheoret/nix/toolchains-file\n\nbuild(nix): define the Rust toolchains in one file",
          "timestamp": "2026-12-31T16:50:18-05:00",
          "tree_id": "81f8af4081ee7a3fca3665131597dd6c4c75f60a",
          "url": "https://github.com/SimonTheoret/erm/commit/fdf55f72a82df061453b6daa08b92cd12098a60a"
        },
        "date": 1798755888140,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/archive-range-http1",
            "value": 1081979,
            "range": "± 23531",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/calendar-ics-http2",
            "value": 1063035,
            "range": "± 21513",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/captions-vtt-http2",
            "value": 1101179,
            "range": "± 38952",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/inventory-xml-http2",
            "value": 1072827,
            "range": "± 32865",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/lookup-dns-http2",
            "value": 1066680,
            "range": "± 14087",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/order-json-http1",
            "value": 1091256,
            "range": "± 29817",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/queue-throttle-http1",
            "value": 1094106,
            "range": "± 29647",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/retired-html-http1",
            "value": 1084679,
            "range": "± 26335",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/scrape-metrics-http1",
            "value": 1072842,
            "range": "± 16106",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/sensor-cbor-http2",
            "value": 1070836,
            "range": "± 14258",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/shipment-sse-http1",
            "value": 1128177,
            "range": "± 63016",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/stations-csv-http1",
            "value": 1080906,
            "range": "± 18486",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/theme-css-http2",
            "value": 1055340,
            "range": "± 15431",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/tile-png-http2",
            "value": 1076505,
            "range": "± 21498",
            "unit": "ns/iter"
          }
        ]
      },
      {
        "commit": {
          "author": {
            "email": "104704678+SimonTheoret@users.noreply.github.com",
            "name": "Simon Théorêt",
            "username": "SimonTheoret"
          },
          "committer": {
            "email": "noreply@github.com",
            "name": "GitHub",
            "username": "web-flow"
          },
          "distinct": true,
          "id": "3ed6bfbb94c3419ca5eaea30424edd896e0bce34",
          "message": "Merge pull request #96 from SimonTheoret/nix/one-file-per-check\n\nbuild(nix): give each check its own file and derivation",
          "timestamp": "2026-12-31T17:13:42-05:00",
          "tree_id": "8157874a2dac1d2c40f16418907c929e2c33b945",
          "url": "https://github.com/SimonTheoret/erm/commit/3ed6bfbb94c3419ca5eaea30424edd896e0bce34"
        },
        "date": 1798756431198,
        "tool": "cargo",
        "benches": [
          {
            "name": "replay_timing/frame_gap/archive-range-http1",
            "value": 1071031,
            "range": "± 21388",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/calendar-ics-http2",
            "value": 1067345,
            "range": "± 15498",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/captions-vtt-http2",
            "value": 1086207,
            "range": "± 27307",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/inventory-xml-http2",
            "value": 1071173,
            "range": "± 21167",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/lookup-dns-http2",
            "value": 1063299,
            "range": "± 10194",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/order-json-http1",
            "value": 1072096,
            "range": "± 15788",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/queue-throttle-http1",
            "value": 1078104,
            "range": "± 22430",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/retired-html-http1",
            "value": 1065938,
            "range": "± 15659",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/scrape-metrics-http1",
            "value": 1065667,
            "range": "± 9064",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/sensor-cbor-http2",
            "value": 1062761,
            "range": "± 13395",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/shipment-sse-http1",
            "value": 1086444,
            "range": "± 60251",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/stations-csv-http1",
            "value": 1066560,
            "range": "± 13520",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/theme-css-http2",
            "value": 1060889,
            "range": "± 15082",
            "unit": "ns/iter"
          },
          {
            "name": "replay_timing/frame_gap/tile-png-http2",
            "value": 1065316,
            "range": "± 17408",
            "unit": "ns/iter"
          }
        ]
      }
    ]
  }
}