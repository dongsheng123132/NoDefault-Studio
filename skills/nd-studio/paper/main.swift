import AppKit
import CoreImage

func report(_ json: [String: Any], code: Int32 = 0) -> Never {
  print(String(decoding: try! JSONSerialization.data(withJSONObject: json, options: [.sortedKeys]), as: UTF8.self))
  exit(code)
}

func png(_ image: CGImage) throws -> Data {
  guard let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
  else { throw CocoaError(.fileWriteUnknown) }
  return data
}

func qr(_ data: Data) -> Data? {
  guard data.count <= 1100,
        let output = CIFilter(name: "CIQRCodeGenerator", parameters: ["inputMessage": data,
          "inputCorrectionLevel": "M"])?.outputImage else { return nil }
  let frame = output.extent.insetBy(dx: -5, dy: -5)
  let source = output.composited(over: CIImage(color: .white)).cropped(to: frame)
    .samplingNearest().transformed(by: CGAffineTransform(scaleX: 10, y: 10))
  let context = CIContext()
  guard let rendered = context.createCGImage(source, from: source.extent),
        let reader = CIDetector(ofType: CIDetectorTypeQRCode, context: context,
          options: [CIDetectorAccuracy: CIDetectorAccuracyHigh]),
        let code = reader.features(in: CIImage(cgImage: rendered)).first as? CIQRCodeFeature,
        let text = code.messageString, Data(text.utf8) == data,
        let encoded = try? png(rendered), let decoded = try? ThemeQR.decode(encoded),
        Data(decoded.utf8) == data else { return nil }
  return encoded
}

func run() throws {
  guard CommandLine.arguments.count == 3 else {
    report(["ok":false,"error":"usage: bash /path/to/studio.sh SOURCE NEW_FOLDER"],code:2)
  }
  let source = URL(fileURLWithPath: CommandLine.arguments[1])
  let destination = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
  let file = try FileHandle(forReadingFrom: source)
  defer { try? file.close() }
  let data = try file.read(upToCount: Theme.byteLimit + 1) ?? Data()
  let theme = try Theme(paperData: data)
  let result = Preview(theme, for: .paper, supportsTwinGlow: true)
  let fm = FileManager.default
  guard !fm.fileExists(atPath: destination.path) else { throw CocoaError(.fileWriteFileExists) }
  let tmp = destination.deletingLastPathComponent().appendingPathComponent(UUID().uuidString)
  try fm.createDirectory(at: tmp, withIntermediateDirectories: false)
  defer { try? fm.removeItem(at: tmp) }
  try data.write(to: tmp.appendingPathComponent("Theme.ndpack"))
  let code = qr(data)
  if let code { try code.write(to: tmp.appendingPathComponent("Scan.png")) }
  let outer = ProofPlate.render(theme, inner: false)
  let inner = ProofPlate.render(theme, inner: true)
  let states = [("Duo-cover",1398,2034),("Duo-inner",2007,2853),("Duo-wide",2853,2007),
                ("iPhone",1290,2796),("iPhone-SE",750,1334),("iPad",2048,2732)]
  let labels = ["Duo · 合上", "Duo · 展开", "Duo · 横向展开", "iPhone", "iPhone SE", "iPad"]
  var figures = ""
  var screens: [[String: Any]] = []
  for ((name,w,h), label) in zip(states, labels) {
    let expanded = name == "Duo-inner" || name == "Duo-wide" || name == "iPad"
    let image = expanded ? inner : outer
    let factor = max(CGFloat(w)/CGFloat(image.width),CGFloat(h)/CGFloat(image.height))
    let width = CGFloat(w)/factor, height = CGFloat(h)/factor
    let rect = CGRect(x:(CGFloat(image.width)-width)/2,y:(CGFloat(image.height)-height)/2,width:width,height:height)
    guard let buffer = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
      bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { throw CocoaError(.fileWriteUnknown) }
    buffer.interpolationQuality = .high
    buffer.scaleBy(x: factor, y: factor)
    buffer.draw(image, in: CGRect(x: -rect.minX, y: -rect.minY,
      width: CGFloat(image.width), height: CGFloat(image.height)))
    if name == "Duo-cover" { ProofPlate.shadeDuoCover(buffer) }
    guard let crop = buffer.makeImage() else { throw CocoaError(.fileWriteUnknown) }
    try png(crop).write(to: tmp.appendingPathComponent(name+".png"))
    let percent = Int((100*(1-width*height/CGFloat(image.width*image.height))).rounded())
    figures += """
    <figure><a href="\(name).png" aria-label="查看 \(label) 原图">
    <span style="aspect-ratio:\(w)/\(h)"><img src="\(name).png" alt="\(label)"></span></a>
    <figcaption>\(label)<small>\(w) × \(h) · 裁去 \(percent)%</small></figcaption></figure>
    """
    screens.append(["name":name,"width":w,"height":h,"inner":expanded,"cropPercent":percent])
  }
  let json: [String:Any] = ["ok":true,"proofMode":"composition","bytes":data.count,"qr":code != nil,
    "screens":screens,"fallbacks":result.adjustments.map { String(describing:$0) }.sorted()]
  try JSONSerialization.data(withJSONObject: json,options:[.prettyPrinted,.sortedKeys])
    .write(to:tmp.appendingPathComponent("report.json"))
  let title = theme.title.replacingOccurrences(of: "&", with: "&amp;")
    .replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;")
  let action = code == nil ? "<p>此稿仅提供文件导入。</p>" : """
    <a href="Scan.png"><img class="qr" src="Scan.png" alt="放大主题二维码"></a>
    <p>在 ND Paper 轻点作品 → 点「！」→ 扫描主题二维码。<br>
    同一台手机上，先把 Scan.png 存入“文件”，再点「从文件识别二维码图片」。</p>
    """
  let html = """
  <!doctype html><html lang="zh"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>\(title) · ND Studio</title>
  <style>
  *{box-sizing:border-box}body{background:#101113;color:#efeae1;font:16px/1.6 system-ui;margin:auto;padding:4%;max-width:1200px}
  header,nav{display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:12px}
  h1,h2{font:500 clamp(25px,4vw,42px)/1.25 Georgia,serif;margin:12px 0;overflow-wrap:anywhere}
  small,p,nav{color:#bcb7ae;font-size:14px}small{display:block;letter-spacing:.04em}
  a{color:#eac894;text-underline-offset:4px}nav{border-block:1px solid #383737;padding:14px 0;margin:20px 0 40px}
  label{cursor:pointer}input{accent-color:#dfb88e}
  section{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,290px),1fr));gap:46px 18px}
  figure{margin:0;text-align:center}figure a{height:clamp(315px,38vw,415px);display:grid;place-items:center}
  span{display:block;position:relative;height:100%;max-width:100%;max-height:100%;border-radius:6%;overflow:hidden;box-shadow:0 14px 26px #0007}
  img{width:100%;display:block}figure img{height:100%}
  figure:nth-child(3) span{width:100%;height:auto}figcaption{margin-top:20px}
  body:has(input:checked) span:before,body:has(input:checked) span:after{position:absolute;inset:0 0 auto;height:21%;
  background:#ffffff18;border-bottom:1px dashed #ffffff94;content:"09:41";font:500 26px/2.5 system-ui;color:#fffd}
  body:has(input:checked) span:after{inset:auto 0 0;height:12%;border-top:1px dashed #ffffff94;border-bottom:none;content:""}
  footer{margin-top:54px;border-top:1px solid #383737;padding:30px 0;text-align:center}
  .qr{width:min(440px,100%);margin:28px auto;image-rendering:pixelated}
  </style>
  <body><header><div><small>ND STUDIO　 /　 PAPER</small><h1>\(title)</h1></div><a href="#try">在手机上试装 ↓</a></header>
  <nav><label><input type="checkbox"> 显示上下遮挡示意</label>点击作品查看原图 · 裁切按面积计算<a href="report.json">查看适配报告</a></nav>
  <p>构图校样 · 仅预览配色、开合与裁切。材质与光影请在 ND Paper 试装。</p><section>\(figures)</section>
  <p>遮挡示意统一标出顶部 21% 和底部 12%，实际位置取决于系统界面和壁纸缩放。</p>
  <footer id="try"><h2>试装「\(title)」</h2>\(action)
  <a download href="Theme.ndpack">下载 Theme.ndpack</a><p>也可直接选择主题文件。确认收藏前可随时取消。</p></footer></body></html>
  """
  try html.write(to:tmp.appendingPathComponent("index.html"), atomically:true, encoding:.utf8)
  try fm.moveItem(at:tmp,to:destination)
  report(json)
}
do { try run() }
catch let e as Theme.Invalid {
  report(["ok":false,"error":String(describing:e),"hint":"Check SKILL.md. Use nine fields for v2 or twelve for Paper v4, 2048 bytes max."],code:1)
}
catch { report(["ok":false,"error":error.localizedDescription],code:1) }
