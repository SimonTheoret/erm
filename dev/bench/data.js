window.BENCHMARK_DATA = {
  "lastUpdate": 1798426589546,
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
      }
    ]
  }
}