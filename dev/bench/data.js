window.BENCHMARK_DATA = {
  "lastUpdate": 1798435047817,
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
      }
    ]
  }
}