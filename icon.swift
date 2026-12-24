// Draws the app icon: swift icon.swift && iconutil -c icns build/Chit.iconset -o AppIcon.icns
import AppKit

let dir = "build/Chit.iconset"
try! FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
let ink = NSColor(srgbRed: 0.11, green: 0.17, blue: 0.40, alpha: 1)

func draw(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let scale = NSAffineTransform()
    scale.scale(by: CGFloat(px) / 1024)
    scale.concat()
    NSGradient(starting: NSColor(srgbRed: 0.98, green: 0.86, blue: 0.40, alpha: 1), ending: NSColor(srgbRed: 1, green: 0.96, blue: 0.66, alpha: 1))!
        .draw(in: NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185), angle: 90)
    ink.setStroke()
    func line(_ width: CGFloat, _ points: [(CGFloat, CGFloat)]) {
        let p = NSBezierPath()
        p.lineWidth = width; p.lineCapStyle = .round; p.lineJoinStyle = .round
        p.move(to: NSPoint(x: points[0].0, y: points[0].1))
        points.dropFirst().forEach { p.line(to: NSPoint(x: $0.0, y: $0.1)) }
        p.stroke()
    }
    line(34, [(245, 690), (385, 700), (390, 560), (240, 550), (248, 700)])
    line(52, [(265, 640), (318, 585), (440, 752)])
    line(46, [(480, 615), (600, 628), (780, 618)])
    line(34, [(242, 420), (382, 428), (388, 290), (238, 282), (246, 430)])
    line(46, [(480, 345), (590, 358), (720, 348)])
    return rep.representation(using: .png, properties: [:])!
}

for size in [16, 32, 128, 256, 512] {
    for s in [1, 2] {
        try! draw(size * s).write(to: URL(fileURLWithPath: "\(dir)/icon_\(size)x\(size)\(s == 2 ? "@2x" : "").png"))
    }
}
