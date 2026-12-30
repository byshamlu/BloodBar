// Draws the app icon: `swift packaging/icon.swift out.iconset`.
import AppKit

let out = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

func color(_ rgb: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(rgb >> 16 & 255) / 255, green: CGFloat(rgb >> 8 & 255) / 255, blue: CGFloat(rgb & 255) / 255, alpha: 1)
}

/// Draws on a 1024-point canvas, with the margin macOS icons leave around their tile.
func draw() {
    let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 186, yRadius: 186)
    NSGradient(starting: color(0x2c2c30), ending: color(0x111113))!.draw(in: tile, angle: -90)

    let drop = NSBezierPath()
    drop.move(to: NSPoint(x: 512, y: 806))
    drop.curve(to: NSPoint(x: 722, y: 428), controlPoint1: NSPoint(x: 572, y: 694), controlPoint2: NSPoint(x: 722, y: 560))
    drop.appendArc(withCenter: NSPoint(x: 512, y: 428), radius: 210, startAngle: 0, endAngle: 180, clockwise: true)
    drop.curve(to: NSPoint(x: 512, y: 806), controlPoint1: NSPoint(x: 302, y: 560), controlPoint2: NSPoint(x: 452, y: 694))
    drop.close()
    NSGradient(starting: color(0xff5c78), ending: color(0xe8203f))!.draw(in: drop, angle: -90)

    // The panel's usage chart, as three bars.
    color(0xf5f5f7).setFill()
    for (i, height) in [92, 200, 144].enumerated() {
        let bar = NSRect(x: 404 + i * 82, y: 332, width: 52, height: height)
        NSBezierPath(roundedRect: bar, xRadius: 26, yRadius: 26).fill()
    }
}

for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let side = points * scale
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: side, pixelsHigh: side, bitsPerSample: 8, samplesPerPixel: 4,
                                   hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        NSGraphicsContext.current!.cgContext.scaleBy(x: CGFloat(side) / 1024, y: CGFloat(side) / 1024)
        draw()
        let name = "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"
        try rep.representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent(name))
    }
}
