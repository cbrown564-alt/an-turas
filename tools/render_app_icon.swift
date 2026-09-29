#!/usr/bin/env swift
// Renders the "Éire sa bhfáinne" app icon: the island inside a gold ring on
// Atlantic ground. The island outline is read from IrelandShape.swift so the
// icon and the in-app island are the same shape.
//
//   swift tools/render_app_icon.swift
//
// Writes default, dark and tinted 1024 px appearances into AppIcon.appiconset.

import AppKit
import CoreGraphics
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let shapeSource = root.appendingPathComponent("ios/AnTuras/IrelandShape.swift")
let iconSet = root.appendingPathComponent("ios/AnTuras/Assets.xcassets/AppIcon.appiconset")

// MARK: Outline

let source = try String(contentsOf: shapeSource, encoding: .utf8)
guard let start = source.range(of: "static let outline: [CGPoint] = ["),
      let end = source.range(of: "]", range: start.upperBound..<source.endIndex) else {
    fatalError("Could not find Ireland.outline in IrelandShape.swift")
}
let body = String(source[start.upperBound..<end.lowerBound])
let pointPattern = try NSRegularExpression(pattern: #"x:\s*([0-9.]+),\s*y:\s*([0-9.]+)"#)
let outline: [CGPoint] = pointPattern
    .matches(in: body, range: NSRange(body.startIndex..., in: body))
    .map { match in
        let x = Double(body[Range(match.range(at: 1), in: body)!])!
        let y = Double(body[Range(match.range(at: 2), in: body)!])!
        return CGPoint(x: x, y: y)
    }
precondition(outline.count > 200, "Outline looks truncated: \(outline.count) points")
let aspect: CGFloat = 0.7519

// MARK: Geometry (Glyph Lab units: a 180-unit canvas)

struct Palette {
    var ground: CGColor?
    var ring: CGColor
    var island: CGColor
    var grain: Bool
}

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha)
}

func render(_ palette: Palette, size: Int = 1024) -> Data {
    let s = CGFloat(size)
    let u = s / 180
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    // Work top-down, like the SVG.
    ctx.translateBy(x: 0, y: s)
    ctx.scaleBy(x: 1, y: -1)
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high

    if let ground = palette.ground {
        ctx.setFillColor(ground)
        ctx.fill(CGRect(x: 0, y: 0, width: s, height: s))
        if palette.grain {
            // A faint, deterministic stone grain so the ground is not plastic-flat.
            var seed: UInt64 = 0x9E3779B97F4A7C15
            func next() -> CGFloat {
                seed ^= seed << 13; seed ^= seed >> 7; seed ^= seed << 17
                return CGFloat(seed % 10_000) / 10_000
            }
            let cell = max(2, s / 512)
            var y: CGFloat = 0
            while y < s {
                var x: CGFloat = 0
                while x < s {
                    let n = next()
                    if n > 0.5 {
                        ctx.setFillColor(rgb(0xF2F3EC, (n - 0.5) * 0.05))
                        ctx.fill(CGRect(x: x, y: y, width: cell, height: cell))
                    }
                    x += cell
                }
                y += cell
            }
        }
    }

    // Ring: r 64, stroke 7, centred.
    ctx.setStrokeColor(palette.ring)
    ctx.setLineWidth(7 * u)
    ctx.strokeEllipse(in: CGRect(x: (90 - 64) * u, y: (90 - 64) * u, width: 128 * u, height: 128 * u))

    // Island: 92 units tall, centred in the ring.
    let h = 92 * u
    let w = h * aspect
    let ox = (s - w) / 2
    let oy = (s - h) / 2
    let path = CGMutablePath()
    for (i, p) in outline.enumerated() {
        let q = CGPoint(x: ox + p.x / aspect * w, y: oy + p.y * h)
        if i == 0 { path.move(to: q) } else { path.addLine(to: q) }
    }
    path.closeSubpath()
    ctx.addPath(path)
    ctx.setFillColor(palette.island)
    ctx.fillPath()

    let image = ctx.makeImage()!
    let rep = NSBitmapImageRep(cgImage: image)
    return rep.representation(using: .png, properties: [:])!
}

let appearances: [(String, Palette)] = [
    ("icon-1024.png", Palette(ground: rgb(0x111C22), ring: rgb(0xC9A13F), island: rgb(0xF2F3EC), grain: true)),
    // Dark: the system supplies the ground.
    ("icon-1024-dark.png", Palette(ground: nil, ring: rgb(0xD7B64D), island: rgb(0xF2F3EC), grain: false)),
    // Tinted: grayscale; the system applies the tint.
    ("icon-1024-tinted.png", Palette(ground: nil, ring: rgb(0xB8B8B8), island: rgb(0xFFFFFF), grain: false)),
]

let fm = FileManager.default
for file in try fm.contentsOfDirectory(atPath: iconSet.path) where file.hasSuffix(".png") {
    try fm.removeItem(at: iconSet.appendingPathComponent(file))
}
for (name, palette) in appearances {
    try render(palette).write(to: iconSet.appendingPathComponent(name))
    print("wrote \(name)")
}

let contents = """
{
  "images" : [
    {
      "filename" : "icon-1024.png",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    },
    {
      "appearances" : [ { "appearance" : "luminosity", "value" : "dark" } ],
      "filename" : "icon-1024-dark.png",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    },
    {
      "appearances" : [ { "appearance" : "luminosity", "value" : "tinted" } ],
      "filename" : "icon-1024-tinted.png",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}

"""
try contents.write(to: iconSet.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
print("wrote Contents.json")
