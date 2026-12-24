import Foundation
import NetworkInspector

func fail(_ message: String) -> Never {
  FileHandle.standardError.write(Data((message + "\n").utf8))
  exit(2)
}
let args = Array(CommandLine.arguments.dropFirst())
let samples: [Sample]
if args.isEmpty {
  samples = try [
    Sample(route: .search, status: 200, milliseconds: 42),
    Sample(route: .search, status: 200, milliseconds: 51),
    Sample(route: .search, status: 503, milliseconds: 890),
    Sample(route: .refresh, status: 401, milliseconds: 120),
    Sample(route: .upload, status: 0, milliseconds: 3000),
  ]
} else {
  guard args == ["-"] else { fail("usage: inspect [-]") }
  var rows: [Sample] = []
  var line = 0
  while let raw = readLine() {
    line += 1
    guard let sample = try? JSONDecoder().decode(Sample.self, from: Data(raw.utf8)) else {
      fail("Invalid input at line \(line)")
    }
    rows.append(sample)
  }
  guard !rows.isEmpty else { fail("No samples") }
  samples = rows
}
let encoder = JSONEncoder()
encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
print(String(decoding: try encoder.encode(Summary.make(samples)), as: UTF8.self))
