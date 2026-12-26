import Foundation

let bytes = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
guard let paper = try? Theme(paperData: bytes) else { exit(1) }
let general = try? Theme(data: bytes)
guard paper.version == 4 ? general == nil : general == paper else { exit(2) }
let object = try JSONSerialization.jsonObject(with: bytes)
let sorted = try JSONSerialization.data(withJSONObject: object, options: [.sortedKeys, .withoutEscapingSlashes])
guard try Theme(paperData: sorted) == paper else { exit(3) }
FileHandle.standardOutput.write(sorted)
