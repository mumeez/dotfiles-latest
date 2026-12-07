// Extracts a running macOS app's real icon to a cached PNG.
// Usage: app_icon <app-name> <output.png> [size]
// Uses NSWorkspace (no AppleScript / TCC prompts); handles .icns and Assets.car.
import Cocoa

let args = CommandLine.arguments
guard args.count >= 3 else {
    FileHandle.standardError.write("usage: app_icon <app-name> <out.png> [size]\n".data(using: .utf8)!)
    exit(1)
}

let target = args[1]
let outPath = args[2]
let size = args.count >= 4 ? (Int(args[3]) ?? 128) : 128

func resolveAppPath(_ s: String) -> String? {
    let fm = FileManager.default
    if s.hasSuffix(".app"), fm.fileExists(atPath: s) { return s }
    let name = s.trimmingCharacters(in: .whitespacesAndNewlines)
    for app in NSWorkspace.shared.runningApplications {
        if app.localizedName == name, let url = app.bundleURL { return url.path }
    }
    return nil
}

guard let appPath = resolveAppPath(target) else { exit(2) }

let source = NSWorkspace.shared.icon(forFile: appPath)
guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil,
                                 pixelsWide: size, pixelsHigh: size,
                                 bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                 isPlanar: false, colorSpaceName: .deviceRGB,
                                 bytesPerRow: 0, bitsPerPixel: 0) else { exit(1) }
rep.size = NSSize(width: size, height: size)

guard let ctx = NSGraphicsContext(bitmapImageRep: rep) else { exit(1) }
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = ctx
source.draw(in: NSRect(x: 0, y: 0, width: size, height: size),
            from: .zero, operation: .copy, fraction: 1.0)
NSGraphicsContext.restoreGraphicsState()

guard let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
let fm = FileManager.default
let outURL = URL(fileURLWithPath: outPath)
let tmpURL = outURL.deletingLastPathComponent()
    .appendingPathComponent(".\(outURL.lastPathComponent).\(ProcessInfo.processInfo.processIdentifier).tmp")
do {
    try png.write(to: tmpURL)
    if fm.fileExists(atPath: outPath) {
        try fm.removeItem(at: outURL)
    }
    try fm.moveItem(at: tmpURL, to: outURL)
} catch {
    try? fm.removeItem(at: tmpURL)
    exit(1)
}
