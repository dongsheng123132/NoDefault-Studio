import CoreGraphics
import Foundation

/// Flat colour studies for layout and cropping only. No production materials or artwork.
enum ProofPlate {
  static func shadeDuoCover(_ c: CGContext) {
    let stops: [CGFloat] = [0,0,0,0, 0,0,0,0.42]
    let ramp = CGGradient(colorSpace: CGColorSpaceCreateDeviceRGB(), colorComponents: stops,
                          locations: nil, count: 2)!
    c.drawLinearGradient(ramp, start: CGPoint(x: 1152, y: 0), end: CGPoint(x: 1398, y: 0), options: [])
  }

  static func render(_ theme: Theme, inner: Bool) -> CGImage {
    let w = inner ? 2892 : 1398, h = inner ? 2892 : 2034
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    let paper = [Theme.Finish.navy: 0x102943, .wine: 0x431c32, .pine: 0x103831, .onyx: 0x201d21]
    let ink = [Theme.Accent.brass: 0xefbb69, .copper: 0xed885c, .silver: 0xbfd4e6]
    func tint(_ rgb: Int, _ opacity: CGFloat = 1) -> CGColor {
      CGColor(red: CGFloat(rgb >> 16)/255, green: CGFloat((rgb >> 8) & 255)/255,
              blue: CGFloat(rgb & 255)/255, alpha: opacity)
    }
    let base = paper[theme.finish]!, accent = ink[theme.accent]!
    let light = theme.nightAccent == .amber ? 0xffdc9a : 0xe1f4ff
    let art = theme.paperArt
    let sea = art?.composition == .estuary
    let sun = art?.composition == .corona
    let full = (art?.opening != .set) == inner
    c.setFillColor(tint(base))
    c.fill(CGRect(x: 0, y: 0, width: w, height: h))
    let unit = CGFloat(w) / 1000
    c.translateBy(x: CGFloat(w)/2, y: CGFloat(h)/2)
    c.scaleBy(x: unit, y: unit)
    if sea {
      c.setFillColor(tint(0x01091a, 0.52))
      c.fill(CGRect(x: -500, y: -800, width: 1000, height: 740))
      for i in 0..<22 {
        let width = CGFloat(16 + i * 5)
        c.setFillColor(tint(accent, 0.55 - CGFloat(i)*0.022))
        c.fill(CGRect(x: -width/2, y: -70 - CGFloat(i * 10), width: width, height: 3))
      }
      c.translateBy(x: 0, y: 96)
    } else if !inner && art == nil {
      c.translateBy(x: -62, y: -58)
    }
    let r: CGFloat = sun ? (inner ? 133 : 119) : sea ? (inner ? 111 : 102) : (inner ? 178 : 119)
    let disk = CGRect(x: -r,y: -r,width: 2*r,height: 2*r)
    c.setStrokeColor(tint(accent))
    c.setLineWidth(art?.surface == .foil ? 4 : 2)
    if sun {
      for _ in 0..<72 {
        c.move(to: CGPoint(x: r+16, y: 0))
        c.addLine(to: CGPoint(x: inner ? 300 : 260, y: 0))
        c.strokePath()
        c.rotate(by: .pi/36)
      }
    } else {
      c.strokeEllipse(in: disk.insetBy(dx: -46, dy: -46))
    }
    c.setFillColor(tint(sun ? accent : light))
    if theme.motif == .twinGlow {
      for dx: CGFloat in [-0.5,0.5] {
        c.fillEllipse(in: disk.insetBy(dx: r*0.64,dy: r*0.64).offsetBy(dx: dx*r,dy: 0))
      }
    } else {
      c.fillEllipse(in: disk)
      if !full {
        c.addEllipse(in: disk)
        c.clip()
        c.setFillColor(tint(base))
        c.fillEllipse(in: sun ? disk.insetBy(dx: 9, dy: 9) : disk.offsetBy(dx: -0.34*r,dy: 0.17*r))
      }
    }
    return c.makeImage()!
  }
}
