// Erzeugt das App-Icon als .iconset
import AppKit

let out = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

func makeBitmap(_ px: Int) -> NSBitmapImageRep {
    guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
                                     samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                     colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)
    else { fatalError("no bitmap") }
    return rep
}

func drawRings() {
    func circle(_ r: CGFloat) -> NSBezierPath {
        NSBezierPath(ovalIn: NSRect(x: 512 - r, y: 512 - r, width: 2 * r, height: 2 * r))
    }
    // Glasscheibe mit Zielringen
    NSColor.white.withAlphaComponent(0.18).setFill()
    circle(300).fill()
    for (r, a, w) in [(300.0, 0.55, 8.0), (220.0, 0.95, 48.0), (120.0, 0.95, 44.0)] {
        NSColor.white.withAlphaComponent(a).setStroke()
        let c = circle(r)
        c.lineWidth = w
        c.stroke()
    }
    NSColor(red: 1.0, green: 0.42, blue: 0.36, alpha: 1).setFill()
    circle(54).fill()
}

func render(_ px: Int) -> Data {
    let rep = makeBitmap(px)
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let t = NSAffineTransform()
    t.scale(by: CGFloat(px) / 1024)
    t.concat()
    let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 186, yRadius: 186)
    NSGradient(starting: NSColor(red: 0.20, green: 0.12, blue: 0.55, alpha: 1),
               ending: NSColor(red: 0.25, green: 0.62, blue: 1.0, alpha: 1))?.draw(in: tile, angle: 90)
    drawRings()
    guard let png = rep.representation(using: .png, properties: [:]) else { fatalError("no PNG") }
    return png
}

for size in [16, 32, 128, 256, 512] {
    try render(size).write(to: out.appendingPathComponent("icon_\(size)x\(size).png"))
    try render(size * 2).write(to: out.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
