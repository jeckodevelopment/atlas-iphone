#!/usr/bin/env swift
import AppKit
import Foundation

let fileURL = URL(fileURLWithPath: #filePath)
let root = fileURL.deletingLastPathComponent().deletingLastPathComponent()
let iconURL = root.appendingPathComponent("Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png")
guard let icon = NSBitmapImageRep(data: try Data(contentsOf: iconURL)),
      icon.pixelsWide == 1024, icon.pixelsHigh == 1024 else {
    fatalError("App icon must be a readable 1024x1024 PNG")
}
print("Verified final app icon: 1024x1024")
