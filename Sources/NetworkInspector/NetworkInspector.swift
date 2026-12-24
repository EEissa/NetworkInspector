import Foundation

/// Configure route tokens in code. Do not derive them from untrusted URLs.
public enum Route: String, Codable, Sendable, CaseIterable {
  case signIn, refresh, search, upload, other
}

/// A deliberate allowlist. Unknown fields are discarded during decoding.
public struct Sample: Decodable, Sendable {
  public let route: Route
  public let status: Int
  public let milliseconds: Int

  public enum InputError: Error { case invalidStatus, invalidDuration }
  private enum CodingKeys: String, CodingKey { case route, status, milliseconds }

  public init(route: Route, status: Int, milliseconds: Int) throws {
    guard status == 0 || (100...599).contains(status) else { throw InputError.invalidStatus }
    guard milliseconds >= 0 else { throw InputError.invalidDuration }
    self.route = route
    self.status = status
    self.milliseconds = milliseconds
  }

  public init(from decoder: Decoder) throws {
    let c = try decoder.container(keyedBy: CodingKeys.self)
    try self.init(
      route: Route(rawValue: c.decode(String.self, forKey: .route)) ?? .other,
      status: c.decode(Int.self, forKey: .status),
      milliseconds: c.decode(Int.self, forKey: .milliseconds))
  }
}

public struct Summary: Encodable, Equatable, Sendable {
  public let route: Route
  public let requests: Int
  public let transportErrors: Int
  public let clientErrors: Int
  public let serverErrors: Int
  public let p50: Int
  public let p95: Int

  /// Quantiles use nearest rank and include failures. Order by tail latency.
  public static func make(_ observations: [Sample]) -> [Summary] {
    let buckets = Dictionary(grouping: observations, by: \.route)
    return buckets.map { route, samples in
      let times = samples.map(\.milliseconds).sorted()
      func rank(_ percent: Int) -> Int { times[(times.count * percent - 1) / 100] }
      return Summary(
        route: route, requests: times.count,
        transportErrors: samples.filter { $0.status == 0 }.count,
        clientErrors: samples.filter { (400..<500).contains($0.status) }.count,
        serverErrors: samples.filter { $0.status >= 500 }.count,
        p50: rank(50), p95: rank(95))
    }.sorted { a, b in
      a.p95 == b.p95 ? a.route.rawValue < b.route.rawValue : a.p95 > b.p95
    }
  }
}
