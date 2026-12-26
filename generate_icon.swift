import Cocoa

// Generates a crisp macOS iconset PNG at requested pixel size.
// Usage: swift generate_icon.swift <output_dir_iconset>

guard CommandLine.arguments.count >= 2 else {
    fputs("Usage: swift generate_icon.swift <output.iconset>\n", stderr)
    exit(1)
}

let iconsetPath = CommandLine.arguments[1]
try FileManager.default.createDirectory(atPath: iconsetPath, withIntermediateDirectories: true)

func renderIcon(pixelSize: Int) -> Data {
    let s = CGFloat(pixelSize)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = NSSize(width: s, height: s)

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    guard let ctx = NSGraphicsContext.current?.cgContext else {
        fatalError("Failed to create graphics context")
    }
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    // macOS Big Sur+ standard safe inset (~9.8% each side)
    let inset = s * 0.098
    let cardRect = NSRect(x: inset, y: inset, width: s - inset * 2, height: s - inset * 2)
    let cornerRadius = cardRect.width * 0.225

    // Subtle drop shadow
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -s * 0.018),
        blur: s * 0.04,
        color: NSColor(white: 0, alpha: 0.28).cgColor
    )
    let bgPath = NSBezierPath(roundedRect: cardRect, xRadius: cornerRadius, yRadius: cornerRadius)
    NSColor(calibratedRed: 0.11, green: 0.13, blue: 0.18, alpha: 1.0).setFill()
    bgPath.fill()
    ctx.restoreGState()

    // Gradient fill inside squircle
    ctx.saveGState()
    bgPath.addClip()
    let gradient = NSGradient(colors: [
        NSColor(calibratedRed: 0.16, green: 0.20, blue: 0.28, alpha: 1.0),
        NSColor(calibratedRed: 0.09, green: 0.11, blue: 0.16, alpha: 1.0)
    ])!
    gradient.draw(in: cardRect, angle: -90)

    // Subtle top ambient sheen
    let sheenRect = NSRect(
        x: cardRect.minX - cardRect.width * 0.1,
        y: cardRect.midY + cardRect.height * 0.08,
        width: cardRect.width * 1.2,
        height: cardRect.height * 0.7
    )
    let sheen = NSGradient(colors: [
        NSColor(white: 1.0, alpha: 0.11),
        NSColor(white: 1.0, alpha: 0.0)
    ])!
    sheen.draw(in: sheenRect, angle: -90)
    ctx.restoreGState()

    // Crisp hairline inner rim
    let rimRect = cardRect.insetBy(dx: max(1.0, s * 0.004), dy: max(1.0, s * 0.004))
    let rimPath = NSBezierPath(roundedRect: rimRect, xRadius: cornerRadius - s * 0.004, yRadius: cornerRadius - s * 0.004)
    NSColor(white: 1.0, alpha: 0.14).setStroke()
    rimPath.lineWidth = max(1.0, s * 0.008)
    rimPath.stroke()

    // Centered white SF Symbol headphones
    let symConfig = NSImage.SymbolConfiguration(pointSize: cardRect.width * 0.45, weight: .semibold)
        .applying(.init(paletteColors: [.white]))
    if let sym = NSImage(systemSymbolName: "headphones", accessibilityDescription: nil)?
        .withSymbolConfiguration(symConfig) {
        let symSize = sym.size
        let symRect = NSRect(
            x: (s - symSize.width) / 2.0,
            y: (s - symSize.height) / 2.0 - s * 0.01,
            width: symSize.width,
            height: symSize.height
        )
        ctx.saveGState()
        ctx.setShadow(
            offset: CGSize(width: 0, height: -s * 0.012),
            blur: s * 0.03,
            color: NSColor(white: 0, alpha: 0.35).cgColor
        )
        sym.draw(in: symRect, from: .zero, operation: .sourceOver, fraction: 1.0)
        ctx.restoreGState()
    }

    // Vibrant Apple green connected dot badge (top-right inside card)
    let dotDiameter = cardRect.width * 0.21
    let dotCenterX = cardRect.maxX - cardRect.width * 0.21
    let dotCenterY = cardRect.maxY - cardRect.height * 0.21
    let ringDiameter = dotDiameter + cardRect.width * 0.055

    // Dark cutout ring behind dot for crisp separation
    let ringRect = NSRect(
        x: dotCenterX - ringDiameter / 2.0,
        y: dotCenterY - ringDiameter / 2.0,
        width: ringDiameter,
        height: ringDiameter
    )
    NSColor(calibratedRed: 0.13, green: 0.16, blue: 0.23, alpha: 1.0).setFill()
    NSBezierPath(ovalIn: ringRect).fill()

    // Green glowing dot
    let dotRect = NSRect(
        x: dotCenterX - dotDiameter / 2.0,
        y: dotCenterY - dotDiameter / 2.0,
        width: dotDiameter,
        height: dotDiameter
    )
    ctx.saveGState()
    ctx.setShadow(
        offset: .zero,
        blur: s * 0.03,
        color: NSColor(calibratedRed: 0.19, green: 0.82, blue: 0.35, alpha: 0.55).cgColor
    )
    let dotGrad = NSGradient(colors: [
        NSColor(calibratedRed: 0.32, green: 0.90, blue: 0.45, alpha: 1.0),
        NSColor(calibratedRed: 0.16, green: 0.76, blue: 0.32, alpha: 1.0)
    ])!
    let dotPath = NSBezierPath(ovalIn: dotRect)
    dotPath.addClip()
    dotGrad.draw(in: dotRect, angle: -90)
    ctx.restoreGState()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let specs: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (filename, px) in specs {
    let data = renderIcon(pixelSize: px)
    let url = URL(fileURLWithPath: iconsetPath).appendingPathComponent(filename)
    try data.write(to: url)
}

print("Generated iconset at \(iconsetPath)")
