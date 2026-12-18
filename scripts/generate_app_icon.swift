#!/usr/bin/env swift
import AppKit
import Foundation
import ImageIO

// Reproducible, editable vector candidate for the iOS app icon.
// It is rendered in Xcode CI; no external design service or image dependency.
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

func fill(_ color: NSColor, path: NSBezierPath) {
    color.setFill()
    path.fill()
}
func stroked(_ color: NSColor, width: CGFloat,
             start: NSPoint, end: NSPoint, c1: NSPoint, c2: NSPoint) {
    let path = NSBezierPath()
    path.move(to: start)
    path.curve(to: end, controlPoint1: c1, controlPoint2: c2)
    path.lineWidth = width
    path.lineCapStyle = .round
    color.setStroke()
    path.stroke()
}
func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat = 0) -> NSBezierPath {
    NSBezierPath(roundedRect: NSRect(x:x,y:y,width:w,height:h), xRadius:r, yRadius:r)
}

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = imageContext
imageContext.imageInterpolation = .high
let burgundy = NSColor(calibratedRed:0.35,green:0.02,blue:0.10,alpha:1)
let gold = NSColor(calibratedRed:0.89,green:0.66,blue:0.35,alpha:1)
let cream = NSColor(calibratedRed:0.98,green:0.90,blue:0.74,alpha:1)
fill(burgundy, path: rect(0,0,1024,1024))

// Three-stage architectural proscenium: restrained decorative arch.
stroked(gold, width:25,
        start:NSPoint(x:214,y:575),end:NSPoint(x:810,y:575),
        c1:NSPoint(x:250,y:925),c2:NSPoint(x:770,y:925))
stroked(cream,width:46,
        start:NSPoint(x:260,y:567),end:NSPoint(x:765,y:567),
        c1:NSPoint(x:304,y:836),c2:NSPoint(x:720,y:836))
stroked(gold,width:18,
        start:NSPoint(x:297,y:575),end:NSPoint(x:727,y:575),
        c1:NSPoint(x:335,y:808),c2:NSPoint(x:689,y:808))

// Keystone above the curtain.
let keystone = NSBezierPath()
keystone.move(to:NSPoint(x:474,y:822))
keystone.line(to:NSPoint(x:550,y:822))
keystone.line(to:NSPoint(x:535,y:755))
keystone.line(to:NSPoint(x:489,y:755))
keystone.close()
fill(cream,path:keystone)

// Columns, bases and capitals on each side.
for x in [CGFloat(206), CGFloat(770)] {
    fill(cream,path:rect(x,324,48,222,10))
    fill(cream,path:rect(x-18,290,84,38,12))
    fill(cream,path:rect(x-14,553,76,23,10))
    fill(cream,path:rect(x-13,581,74,14,7))
}

// Curtain panels swept toward the sides.
for mirrored in [false,true] {
    let left = mirrored ? CGFloat(1) : CGFloat(-1)
    let center = CGFloat(512)
    let panel = NSBezierPath()
    panel.move(to:NSPoint(x:center+left*43,y:744))
    panel.curve(to:NSPoint(x:center+left*221,y:445),
                controlPoint1:NSPoint(x:center+left*37,y:574),
                controlPoint2:NSPoint(x:center+left*175,y:464))
    panel.curve(to:NSPoint(x:center+left*164,y:376),
                controlPoint1:NSPoint(x:center+left*190,y:434),
                controlPoint2:NSPoint(x:center+left*160,y:422))
    panel.curve(to:NSPoint(x:center+left*43,y:744),
                controlPoint1:NSPoint(x:center+left*175,y:565),
                controlPoint2:NSPoint(x:center+left*59,y:622))
    panel.close()
    fill(cream,path:panel)
}

// Location marker communicates the app's performance-discovery purpose.
let pin = NSBezierPath()
pin.move(to:NSPoint(x:512,y:278))
pin.curve(to:NSPoint(x:421,y:426),
          controlPoint1:NSPoint(x:489,y:321),
          controlPoint2:NSPoint(x:421,y:360))
pin.curve(to:NSPoint(x:603,y:426),
          controlPoint1:NSPoint(x:421,y:550),
          controlPoint2:NSPoint(x:603,y:550))
pin.curve(to:NSPoint(x:512,y:278),
          controlPoint1:NSPoint(x:603,y:360),
          controlPoint2:NSPoint(x:535,y:321))
pin.close()
fill(gold,path:pin)
fill(burgundy,path:NSBezierPath(ovalIn:NSRect(x:485,y:426,width:54,height:54)))

// A soft stage horizon remains visible at small Home Screen sizes.
stroked(gold,width:20,
        start:NSPoint(x:151,y:262),end:NSPoint(x:873,y:262),
        c1:NSPoint(x:333,y:360),c2:NSPoint(x:691,y:360))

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
