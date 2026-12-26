import Cocoa

let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon-1024.png"
let size = NSSize(width: 1024, height: 1024)
let image = NSImage(size: size)
image.lockFocus()

let background = NSColor(red: 0.05, green: 0.07, blue: 0.15, alpha: 1)
background.setFill()
NSBezierPath(rect: NSRect(origin: .zero, size: size)).fill()

// Stars (AppKit origin is bottom-left)
NSColor(red: 1, green: 0.94, blue: 0.7, alpha: 1).setFill()
for (x, y, r) in [(180.0, 844.0, 10.0), (820.0, 874.0, 8.0), (760.0, 724.0, 6.0),
                  (250.0, 684.0, 6.0), (880.0, 264.0, 8.0), (150.0, 224.0, 7.0)] {
    NSBezierPath(ovalIn: NSRect(x: x - r, y: y - r, width: r * 2, height: r * 2)).fill()
}

// Moon crescent
NSColor(red: 0.98, green: 0.8, blue: 0.08, alpha: 1).setFill()
NSBezierPath(ovalIn: NSRect(x: 300, y: 354, width: 460, height: 460)).fill()
background.setFill()
NSBezierPath(ovalIn: NSRect(x: 430, y: 444, width: 420, height: 420)).fill()

// Leaf
NSColor(red: 0.29, green: 0.87, blue: 0.5, alpha: 1).setFill()
NSBezierPath(ovalIn: NSRect(x: 560, y: 224, width: 290, height: 190)).fill()
NSColor(red: 0.08, green: 0.33, blue: 0.18, alpha: 1).setStroke()
let vein = NSBezierPath()
vein.move(to: NSPoint(x: 580, y: 244))
vein.line(to: NSPoint(x: 830, y: 394))
vein.lineWidth = 14
vein.stroke()

// Aa
let text = "Aa" as NSString
let attrs: [NSAttributedString.Key: Any] = [
    .font: NSFont.boldSystemFont(ofSize: 190),
    .foregroundColor: NSColor.white
]
text.draw(at: NSPoint(x: 140, y: 110), withAttributes: attrs)

image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiff),
      let png = bitmap.representation(using: .png, properties: [:]) else {
    fputs("failed to render icon\n", stderr)
    exit(1)
}
let url = URL(fileURLWithPath: outputPath)
try FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                        withIntermediateDirectories: true)
try png.write(to: url)
print("wrote \(outputPath) \(png.count) bytes")
