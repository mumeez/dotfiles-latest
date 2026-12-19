import AppKit
import Foundation

// Lightweight top-edge hover helper for SketchyBar on notched macOS displays.
// Keeps SketchyBar topmost=on (100% clickable), and hides SketchyBar whenever
// the cursor is held at the very top bezel (<= 1pt) so macOS's native menu bar
// can slide down cleanly, then restores SketchyBar once the cursor moves away.

let sketchybarPath = "/opt/homebrew/bin/sketchybar"

func setBarHidden(_ hidden: Bool) {
    let task = Process()
    task.executableURL = URL(fileURLWithPath: sketchybarPath)
    task.arguments = ["--bar", hidden ? "hidden=on" : "hidden=off"]
    try? task.run()
    task.waitUntilExit()
}

signal(SIGTERM) { _ in
    setBarHidden(false)
    exit(0)
}
signal(SIGINT) { _ in
    setBarHidden(false)
    exit(0)
}

var barHidden = false
var topEdgeStart: Date? = nil
var awayStart: Date? = nil

let revealDelay: TimeInterval = 0.20   // Hold at y=0 bezel for 200ms to reveal macOS menu bar
let restoreDelay: TimeInterval = 0.45  // Stay below y=48 for 450ms to restore SketchyBar

func distanceFromTopEdge() -> CGFloat {
    let loc = NSEvent.mouseLocation
    for screen in NSScreen.screens {
        if NSMouseInRect(loc, screen.frame, false) {
            return screen.frame.maxY - loc.y
        }
    }
    if let main = NSScreen.main {
        return main.frame.maxY - loc.y
    }
    return 999
}

let timer = Timer.scheduledTimer(withTimeInterval: 0.04, repeats: true) { _ in
    let dist = distanceFromTopEdge()
    let now = Date()

    if !barHidden {
        if dist <= 1.5 {
            if topEdgeStart == nil {
                topEdgeStart = now
            } else if now.timeIntervalSince(topEdgeStart!) >= revealDelay {
                barHidden = true
                topEdgeStart = nil
                awayStart = nil
                setBarHidden(true)
            }
        } else {
            topEdgeStart = nil
        }
    } else {
        if dist > 48.0 && NSEvent.pressedMouseButtons == 0 {
            if awayStart == nil {
                awayStart = now
            } else if now.timeIntervalSince(awayStart!) >= restoreDelay {
                barHidden = false
                awayStart = nil
                topEdgeStart = nil
                setBarHidden(false)
            }
        } else {
            awayStart = nil
        }
    }
}

RunLoop.current.add(timer, forMode: .common)
RunLoop.current.run()
