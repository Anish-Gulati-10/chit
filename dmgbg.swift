// Draws the "drag to Applications" backdrop: swift dmgbg.swift
import AppKit

let ink = NSColor(srgbRed: 0.11, green: 0.17, blue: 0.40, alpha: 1)

func draw(_ scale: Int) {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 600 * scale, pixelsHigh: 400 * scale, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: 600, height: 400)
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSGradient(starting: NSColor(srgbRed: 0.99, green: 0.90, blue: 0.48, alpha: 1), ending: NSColor(srgbRed: 1, green: 0.96, blue: 0.66, alpha: 1))!
        .draw(in: NSRect(x: 0, y: 0, width: 600, height: 400), angle: 90)

    func write(_ text: String, _ size: CGFloat, fromTop: CGFloat, alpha: CGFloat = 1) {
        let style: [NSAttributedString.Key: Any] = [.font: NSFont(name: "Bradley Hand", size: size)!,
                                                    .foregroundColor: ink.withAlphaComponent(alpha)]
        let width = (text as NSString).size(withAttributes: style).width
        (text as NSString).draw(at: NSPoint(x: (600 - width) / 2, y: 400 - fromTop - size), withAttributes: style)
    }
    write("drag Chit into Applications", 30, fromTop: 44)
    write("Blocked on first open? System Settings → Privacy & Security → Open Anyway", 14, fromTop: 340, alpha: 0.75)

    // hand-drawn arrow between the two icons
    ink.setStroke()
    let arrow = NSBezierPath()
    arrow.lineWidth = 4; arrow.lineCapStyle = .round; arrow.lineJoinStyle = .round
    arrow.move(to: NSPoint(x: 245, y: 196))
    arrow.curve(to: NSPoint(x: 355, y: 200), controlPoint1: NSPoint(x: 278, y: 222), controlPoint2: NSPoint(x: 320, y: 222))
    arrow.move(to: NSPoint(x: 336, y: 207))
    arrow.line(to: NSPoint(x: 356, y: 199))
    arrow.line(to: NSPoint(x: 349, y: 220))
    arrow.stroke()
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "build/dmg-\(scale)x.png"))
}
draw(1); draw(2)
