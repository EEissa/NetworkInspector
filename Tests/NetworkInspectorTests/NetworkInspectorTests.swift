import Foundation
import NetworkInspector
import Testing

@Test func distinguishTransportFromHTTPErrors() throws {
  let batch = try [0, 201, 302, 400, 499, 500, 599].map {
    try Sample(route: .upload, status: $0, milliseconds: 10)
  }
  let s = try #require(Summary.make(batch).first)
  #expect(s.requests == 7)
  #expect(s.transportErrors == 1)
  #expect(s.clientErrors == 2)
  #expect(s.serverErrors == 2)
}

@Test func nearestRankSkipsTheSingleWorstOfTwenty() throws {
  let batch = try (1...20).reversed().map {
    try Sample(route: .search, status: 200, milliseconds: $0)
  }
  let s = try #require(Summary.make(batch).first)
  #expect(s.p50 == 10)
  #expect(s.p95 == 19)
}

@Test func untrustedFieldsNeverReachReport() throws {
  let input =
    #"{"route":"private-path","url":"private-link","headers":{"secret":"private-key"},"status":201,"milliseconds":123}"#
  let sample = try JSONDecoder().decode(Sample.self, from: Data(input.utf8))
  let output = try JSONEncoder().encode(Summary.make([sample]))
  #expect(sample.route == .other)
  #expect(!String(decoding: output, as: UTF8.self).contains("private"))
}

@Test func rejectInvalidSamples() throws {
  #expect(throws: Sample.InputError.invalidDuration) {
    try Sample(route: .search, status: 200, milliseconds: -1)
  }
  for status in [-1, 1, 99, 600] {
    #expect(throws: Sample.InputError.invalidStatus) {
      try Sample(route: .refresh, status: status, milliseconds: 1)
    }
  }
}

@Test func stableOrderingForEqualLatency() throws {
  let input = try [Route.upload, .refresh].map {
    try Sample(route: $0, status: 204, milliseconds: 2)
  }
  #expect(Summary.make(input).map(\.route) == [.refresh, .upload])
  #expect(Summary.make([]).isEmpty)
}
