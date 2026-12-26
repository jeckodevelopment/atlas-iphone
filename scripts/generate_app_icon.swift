#!/usr/bin/env swift
import AppKit
import Foundation
import ImageIO

// Reproducible vector artwork for the Opera+ Atlas iOS app icon.
// iOS applies the rounded-corner mask; the artwork fills the full square canvas.
let fileURL = URL(fileURLWithPath: #filePath)
let root = fileURL.deletingLastPathComponent().deletingLastPathComponent()
let iconDirectory = root.appendingPathComponent("Resources/Assets.xcassets/AppIcon.appiconset")
try FileManager.default.createDirectory(at: iconDirectory, withIntermediateDirectories: true)
let destination = iconDirectory.appendingPathComponent("AppIcon.png")

let size = 1024
guard let bitmap = CGContext(data: nil, width: size, height: size,
                             bitsPerComponent: 8, bytesPerRow: 0,
                             space: CGColorSpaceCreateDeviceRGB(),
                             bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
else { fatalError("Unable to create 1024px Core Graphics context") }
let imageContext = NSGraphicsContext(cgContext: bitmap, flipped: false)

func fill(_ color: NSColor, _ path: NSBezierPath) {
    color.setFill()
    path.fill()
}

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = imageContext
imageContext.imageInterpolation = .high

let burgundy = NSColor(calibratedRed: 0.365, green: 0.018, blue: 0.095, alpha: 1)
let ivory = NSColor(calibratedRed: 0.985, green: 0.925, blue: 0.795, alpha: 1)
let gold = NSColor(calibratedRed: 0.88, green: 0.65, blue: 0.27, alpha: 1)
fill(burgundy, NSBezierPath(rect: NSRect(x: 0, y: 0, width: size, height: size)))

// A single proscenium silhouette: broad enough to remain clear at Home Screen size.
let arch = NSBezierPath()
arch.windingRule = .evenOdd
arch.move(to: NSPoint(x: 236, y: 244))
arch.line(to: NSPoint(x: 236, y: 493))
arch.curve(to: NSPoint(x: 788, y: 493),
           controlPoint1: NSPoint(x: 236, y: 760),
           controlPoint2: NSPoint(x: 788, y: 760))
arch.line(to: NSPoint(x: 788, y: 244))
arch.line(to: NSPoint(x: 688, y: 244))
arch.line(to: NSPoint(x: 688, y: 485))
arch.curve(to: NSPoint(x: 336, y: 485),
           controlPoint1: NSPoint(x: 688, y: 651),
           controlPoint2: NSPoint(x: 336, y: 651))
arch.line(to: NSPoint(x: 336, y: 244))
arch.close()
fill(ivory, arch)

// A four-point glint at center: the light of a performance, not a location pin.
let star = NSBezierPath()
star.move(to: NSPoint(x: 512, y: 600))
star.line(to: NSPoint(x: 536, y: 515))
star.line(to: NSPoint(x: 642, y: 480))
star.line(to: NSPoint(x: 536, y: 445))
star.line(to: NSPoint(x: 512, y: 360))
star.line(to: NSPoint(x: 488, y: 445))
star.line(to: NSPoint(x: 382, y: 480))
star.line(to: NSPoint(x: 488, y: 515))
star.close()
fill(gold, star)

imageContext.flushGraphics()
NSGraphicsContext.restoreGraphicsState()

guard let result = bitmap.makeImage(),
      let destinationContext = CGImageDestinationCreateWithURL(
        destination as CFURL, "public.png" as CFString, 1, nil) else {
    fatalError("PNG output initialization failed")
}
CGImageDestinationAddImage(destinationContext, result, nil)
guard CGImageDestinationFinalize(destinationContext) else {
    fatalError("PNG output writing failed")
}
print("Created \(destination.path): \(size)x\(size)")
