import CoreImage
import Foundation
import ImageIO
import Vision

/// Read only a single QR, using the same payload boundary as the live scanner.
enum ThemeQR {
  enum Failure: LocalizedError {
    case image, count, unreadable, unavailable, wrongCode
    var errorDescription: String? {
      switch self {
      case .image: return "请选择清晰的 PNG 或 JPEG 二维码图片，大小不超过 8 MiB。"
      case .count: return "图片中需要恰好一个二维码。请裁掉其他码，保留完整白边。"
      case .unreadable: return "无法识别二维码文字，请换用原图或选择主题文件。"
      case .unavailable: return "相机暂时不可用。请重新扫描或选择二维码图片。"
      case .wrongCode: return "需要 Paper 主题码。计算器取件码请在 ND Calc 中扫描。"
      }
    }
  }

  static let imageLimit = 8 * 1024 * 1024
  static func decode(_ data: Data) throws -> String {
    guard data.count <= imageLimit,
          let source = CGImageSourceCreateWithData(data as CFData, nil),
          let kind = CGImageSourceGetType(source) as String?, ["public.png","public.jpeg"].contains(kind),
          CGImageSourceGetCount(source) == 1,
          let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 2400
          ] as CFDictionary) else { throw Failure.image }
    #if targetEnvironment(simulator)
    // The Duo simulator's Vision revisions 3 and 4 return no detections for the
    // Studio fixture. Use the same software reader as the Studio QR preflight.
    let context = CIContext(options: [.useSoftwareRenderer: true])
    guard let reader = CIDetector(ofType: CIDetectorTypeQRCode, context: context,
                                  options: [CIDetectorAccuracy: CIDetectorAccuracyHigh])
    else { throw Failure.unreadable }
    let matches = reader.features(in: CIImage(cgImage: image))
    guard matches.count == 1 else { throw Failure.count }
    guard let text = (matches.first as? CIQRCodeFeature)?.messageString else { throw Failure.unreadable }
    #else
    let request = VNDetectBarcodesRequest()
    request.symbologies = [.qr]
    do { try VNImageRequestHandler(cgImage: image).perform([request]) }
    catch { throw Failure.unreadable }
    guard let matches = request.results, matches.count == 1 else { throw Failure.count }
    guard let text = matches.first?.payloadStringValue else { throw Failure.unreadable }
    #endif
    return text
  }
}
