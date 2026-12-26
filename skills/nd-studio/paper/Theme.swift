import Foundation

/// Validated values only. No Codable initializer that bypasses the import boundary.
public struct Theme: Equatable, Sendable {
  public enum Finish: String, Sendable { case navy, pine, wine, onyx }
  public enum Accent: String, Sendable { case brass, copper, silver }
  public enum Night: String, Sendable { case moon, amber }
  public enum Motion: String, Sendable { case still, mechanical }
  public enum Layout: String, Sendable { case standard, left, right }
  public enum Motif: String, Sendable { case lunar, twinGlow }
  public enum ClockTap: String, Sendable { case movement, tubeTest }
  public enum MinuteGlow: String, Sendable { case steady, ember }
  public enum Composition: String, Sendable { case estuary, corona }
  public enum Surface: String, Sendable { case ink, foil }
  public enum Opening: String, Sendable { case rise, set }
  public struct PaperArt: Equatable, Sendable {
    public let composition: Composition
    public let surface: Surface
    public let opening: Opening
  }
  public let paperArt: PaperArt?
  public let version: Int
  public let clockTap: ClockTap?
  public let minuteGlow: MinuteGlow?
  public enum Invalid: Error { case size, format, version, fields, value }
  public static let byteLimit = 2048
  public let title, plate: String
  public let finish: Finish
  public let accent: Accent
  public let nightAccent: Night
  public let motion: Motion
  public let layout: Layout
  public let motif: Motif

  public init(data: Data) throws { try self.init(data, paper: false) }
  public init(paperData: Data) throws { try self.init(paperData, paper: true) }

  private init(_ data: Data, paper: Bool) throws {
    guard data.count <= Self.byteLimit else { throw Invalid.size }
    guard let text = String(data: data, encoding: .utf8),
      let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else { throw Invalid.format }

    // A flat document has exactly one unquoted colon per distinct member.
    // Counting after parsing catches duplicate keys including escaped aliases.
    var quoted = false
    var escaped = false
    var members = 0
    var raw = ""
    for c in text.unicodeScalars {
      if escaped {
        escaped = false
        continue
      }
      if quoted && c == "\\" {
        escaped = true
        continue
      }
      if c == "\"" {
        quoted.toggle()
        continue
      }
      if !quoted {
        if c == ":" { members += 1 }
        if !c.properties.isWhitespace { raw.unicodeScalars.append(c) }
      }
    }
    guard members == obj.count, !raw.contains(",}") else { throw Invalid.fields }
    guard let version = obj["version"] as? Int, ([1, 2, 3].contains(version) || (paper && version == 4)),
      raw.split(whereSeparator: { ",{}".contains($0) }).filter({ $0 != ":" }) == [
        Substring(":\(version)")
      ]
    else { throw Invalid.version }
    var keys: Set<String> = ["version", "title", "plate", "finish", "accent", "nightAccent"]
    if version == 3 { keys.formUnion(["clockTap","minuteGlow"]) }
    if version == 4 { keys.formUnion(["composition", "surface", "opening"]) }
    if version >= 2 { keys.formUnion(["motif", "layout", "motion"]) }
    guard Set(obj.keys) == keys else { throw Invalid.fields }
    func field(_ key: String, max: Int = 24) throws -> String {
      guard let value = obj[key] as? String, value.unicodeScalars.count <= max,
        !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
        !value.unicodeScalars.contains(where: {
          [.control, .format, .lineSeparator, .paragraphSeparator].contains(
            $0.properties.generalCategory)
        })
      else { throw Invalid.value }
      return value
    }
    title = try field("title")
    plate = try field("plate", max: 12)
    guard let f = try Finish(rawValue: field("finish")),
      let a = try Accent(rawValue: field("accent")),
      let n = try Night(rawValue: field("nightAccent")),
      let m = try Motion(rawValue: version == 1 ? "mechanical" : field("motion")),
      let l = try Layout(rawValue: version == 1 ? "standard" : field("layout")),
      let motif = try Motif(rawValue: version == 1 ? "lunar" : field("motif"))
    else { throw Invalid.value }
    if version == 4 {
      guard l == .standard, motif == .lunar,
        let scene = try Composition(rawValue: field("composition")),
        let surface = try Surface(rawValue: field("surface")),
        let opening = try Opening(rawValue: field("opening"))
      else { throw Invalid.value }
      paperArt = PaperArt(composition: scene, surface: surface, opening: opening)
    } else { paperArt = nil }
    guard version >= 3 || f != .onyx else { throw Invalid.value }
    finish = f
    accent = a
    nightAccent = n
    motion = m
    layout = l
    self.version = version
    self.motif = motif
    if version == 3 {
      guard motif == .twinGlow, let tap = try ClockTap(rawValue:field("clockTap")),
        let glow = try MinuteGlow(rawValue:field("minuteGlow")) else { throw Invalid.value }
      clockTap = tap
      minuteGlow = glow
    } else {
      clockTap = nil
      minuteGlow = nil
    }
  }
}

/// Host capabilities are supplied by native code, never by the document.
public struct Preview: Equatable, Sendable {
  public enum Product: CaseIterable, Sendable { case camera, clock, calculator, watch, record, tide, instruments, paper }
  public enum Adjustment: Hashable, Sendable { case motif, layout, motion, clockTap, minuteGlow }
  public let clockTap: Theme.ClockTap?
  public let minuteGlow: Theme.MinuteGlow?
  public let product: Product
  public let requested: Theme
  public let motif: Theme.Motif
  public let layout: Theme.Layout
  public let motion: Theme.Motion
  public let adjustments: Set<Adjustment>

  public init(
    _ theme: Theme, for product: Product, supportsTwinGlow: Bool = false,
    supportsSideLayout: Bool = false, reduceMotion: Bool = false, lowPower: Bool = false
  ) {
    self.product = product
    requested = theme
    motif = supportsTwinGlow ? theme.motif : .lunar
    layout =
      supportsSideLayout && [.camera, .calculator, .record].contains(product)
      ? theme.layout : .standard
    motion = reduceMotion || lowPower || product == .watch || (product == .paper && theme.paperArt == nil) ? .still : theme.motion
    let canBind = product == .clock && motif == .twinGlow
    clockTap = canBind ? theme.clockTap : nil
    minuteGlow = canBind ? (motion == .still && theme.minuteGlow == .ember ? .steady : theme.minuteGlow) : nil
    var changes = Set<Adjustment>()
    if clockTap != theme.clockTap { changes.insert(.clockTap) }
    if minuteGlow != theme.minuteGlow { changes.insert(.minuteGlow) }
    if motif != theme.motif { changes.insert(.motif) }
    if motion != theme.motion { changes.insert(.motion) }
    if layout != theme.layout { changes.insert(.layout) }
    adjustments = changes
  }
}
