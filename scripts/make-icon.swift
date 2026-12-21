// Draws the app icon: App/Resources/AppIcon.icns and docs/icon.png.
// Usage: swift scripts/make-icon.swift
// The earbuds are drawn here rather than taken from SF Symbols, whose license rules out app icons.
import AppKit

func color(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: alpha)
}

func withState(_ body: () -> Void) {
    NSGraphicsContext.saveGraphicsState()
    body()
    NSGraphicsContext.restoreGraphicsState()
}

func shadow(_ alpha: CGFloat, blur: CGFloat, y: CGFloat, scale: CGFloat) {
    // Shadows ignore the current transform, so they are scaled by hand.
    let shadow = NSShadow()
    shadow.shadowColor = color(0x001A4D, alpha)
    shadow.shadowBlurRadius = blur * scale
    shadow.shadowOffset = NSSize(width: 0, height: y * scale)
    shadow.set()
}

func rotated(_ path: NSBezierPath, _ degrees: CGFloat, around p: NSPoint) -> NSBezierPath {
    let t = NSAffineTransform()
    t.translateX(by: p.x, yBy: p.y)
    t.rotate(byDegrees: degrees)
    t.translateX(by: -p.x, yBy: -p.y)
    return t.transform(path)
}

/// The left bud, on the 1024 pt canvas: silicone tip, stem, head, vent.
func drawBud(scale: CGFloat) {
    let center = NSPoint(x: 372, y: 610)
    let tip = rotated(NSBezierPath(ovalIn: NSRect(x: 232, y: 530, width: 100, height: 156)), -18, around: center)
    let stem = NSBezierPath(roundedRect: NSRect(x: 382, y: 268, width: 88, height: 370), xRadius: 44, yRadius: 44)
    let head = rotated(NSBezierPath(ovalIn: NSRect(x: 262, y: 506, width: 220, height: 208)), -18, around: center)

    withState {
        shadow(0.35, blur: 34, y: -16, scale: scale)
        color(0xC9D6E8).setFill()
        tip.fill()
    }
    withState {
        shadow(0.35, blur: 34, y: -16, scale: scale)
        color(0xE6EDF6).setFill()
        stem.fill()
    }
    NSGradient(colors: [color(0xFFFFFF), color(0xDCE5F1)])!.draw(in: stem, angle: 0)
    withState {
        shadow(0.18, blur: 22, y: -8, scale: scale)
        color(0xFFFFFF).setFill()
        head.fill()
    }
    NSGradient(colors: [color(0xFFFFFF), color(0xE3EAF4)])!.draw(in: head, angle: -70)
    let vent = rotated(NSBezierPath(roundedRect: NSRect(x: 366, y: 640, width: 66, height: 24), xRadius: 12, yRadius: 12),
                       -24, around: NSPoint(x: 399, y: 652))
    color(0x26334A).setFill()
    vent.fill()
}

func render(size: Int) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    let scale = CGFloat(size) / 1024
    withState {
        let context = NSGraphicsContext(bitmapImageRep: rep)!
        NSGraphicsContext.current = context
        context.cgContext.scaleBy(x: scale, y: scale)

        // macOS icon grid: an 824 pt tile centred on the 1024 pt canvas.
        let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
        withState {
            shadow(0.3, blur: 20, y: -8, scale: scale)
            color(0x1467E8).setFill()
            tile.fill()
        }
        NSGradient(colors: [color(0x5CC8FF), color(0x1A63F0)])!.draw(in: tile, angle: -90)

        drawBud(scale: scale)
        context.cgContext.translateBy(x: 1024, y: 0)
        context.cgContext.scaleBy(x: -1, y: 1)
        drawBud(scale: scale)
    }
    return rep
}

func png(_ size: Int) -> Data { render(size: size).representation(using: .png, properties: [:])! }

let root = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let iconset = FileManager.default.temporaryDirectory.appending(path: "ToolbarAirPods.iconset")
try? FileManager.default.removeItem(at: iconset)
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try png(base).write(to: iconset.appending(path: "icon_\(base)x\(base).png"))
    try png(base * 2).write(to: iconset.appending(path: "icon_\(base)x\(base)@2x.png"))
}
try png(512).write(to: root.appending(path: "docs/icon.png"))

let iconutil = Process()
iconutil.executableURL = URL(filePath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", root.appending(path: "App/Resources/AppIcon.icns").path]
try iconutil.run()
iconutil.waitUntilExit()
exit(iconutil.terminationStatus)
