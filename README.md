# NetworkInspector

**Find the slow route without printing a single URL, header or request body.**

An offline Swift library and CLI for small batches of network measurements. It works on events your app supplies. It never intercepts traffic.

```sh
swift run inspect
swift run inspect - < Examples/requests.jsonl
swift test
```

### What the sample tells you

| Route | Requests | p50 | p95 | Transport | 4xx | 5xx |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| upload | 1 | 3000 ms | 3000 ms | 1 | 0 | 0 |
| search | 3 | 51 ms | 890 ms | 0 | 0 | 1 |
| refresh | 1 | 120 ms | 120 ms | 0 | 1 | 0 |

The slowest request never returned an HTTP response. Search looks fast at the median but one request took 890 ms. With just three samples p95 is the maximum. Inspect the counts before drawing conclusions.

### Capture

```swift
import NetworkInspector
let sample = try Sample(route: .search, status: 200, milliseconds: 41)
let report = Summary.make([sample])
```

Record a route token at the call site. Emit one JSON object per line with `route`, integer `status` (100–599, or 0 for transport failure), and nonnegative integer `milliseconds`. Route choices are signIn, refresh, search, upload and other. Unknown strings map to other. The CLI rejects invalid records with the line number and status 2. It never echoes the raw input.

### Trade-offs

The allowlist applies to generated reports. It cannot protect raw input files, so avoid collecting sensitive fields. Route names, small counts and timings can still be sensitive. Exact nearest-rank percentiles include failures, require all observations in memory and take O(n log n) time. For long-running telemetry, consider bounded windows and histogram buckets.

Swift 6 · macOS 13+ demo · iOS 16+ library · no third-party dependencies.
