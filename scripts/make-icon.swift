#!/usr/bin/env swift
// Draws the ScrollFix app icon and writes it as an .icns file (and optionally
// a 1024 px PNG for the README).
//
// Usage: swift scripts/make-icon.swift <AppIcon.icns> [preview.png]
//
// The artwork is plain Core Graphics, so the icon can be regenerated on any Mac
// without design tools: a blue squircle with a white mouse, and two arrows
// pointing in opposite directions for the two scroll directions.
import AppKit
import CoreGraphics
import Foundation

let canvas: CGFloat = 1024

func color(_ hex: UInt32, alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha
    )
}

/// A superellipse, close to the continuous-corner shape of macOS app icons.
func squircle(in rect: CGRect, exponent n: CGFloat = 5) -> CGPath {
    let path = CGMutablePath()
    let a = rect.width / 2
    let b = rect.height / 2
    let steps = 720
    for i in 0...steps {
        let t = CGFloat(i) / CGFloat(steps) * 2 * .pi
        let c = cos(t)
        let s = sin(t)
        let x = rect.midX + a * (c < 0 ? -1 : 1) * pow(abs(c), 2 / n)
        let y = rect.midY + b * (s < 0 ? -1 : 1) * pow(abs(s), 2 / n)
        if i == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
    }
    path.closeSubpath()
    return path
}

/// A vertical arrow with a rounded shaft and a rounded triangular head.
/// The shaft and the head are separate paths: filling them as one path would
/// cut a hole where they overlap.
func arrow(centerX: CGFloat, tailY: CGFloat, tipY: CGFloat, shaftWidth: CGFloat, headWidth: CGFloat) -> [CGPath] {
    let direction: CGFloat = tipY > tailY ? 1 : -1
    let headLength = headWidth * 0.78
    let headBaseY = tipY - direction * headLength

    // The shaft runs well into the head so the two join without a seam.
    let joinY = headBaseY + direction * headLength * 0.4
    let shaft = CGRect(
        x: centerX - shaftWidth / 2, y: min(tailY, joinY), width: shaftWidth, height: abs(joinY - tailY))
    let shaftPath = CGPath(
        roundedRect: shaft, cornerWidth: shaftWidth / 2, cornerHeight: shaftWidth / 2, transform: nil)

    // Head with softened corners.
    let tip = CGPoint(x: centerX, y: tipY)
    let left = CGPoint(x: centerX - headWidth / 2, y: headBaseY)
    let right = CGPoint(x: centerX + headWidth / 2, y: headBaseY)
    let radius = headWidth * 0.09
    let head = CGMutablePath()
    head.move(to: CGPoint(x: centerX, y: headBaseY))
    head.addArc(tangent1End: left, tangent2End: tip, radius: radius)
    head.addArc(tangent1End: tip, tangent2End: right, radius: radius)
    head.addArc(tangent1End: right, tangent2End: left, radius: radius)
    head.closeSubpath()
    return [shaftPath, head]
}

/// Fills the paths as a single shape, so shadow and transparency apply to their union.
func fill(_ paths: [CGPath], in ctx: CGContext, color fillColor: CGColor) {
    ctx.beginTransparencyLayer(auxiliaryInfo: nil)
    ctx.setFillColor(fillColor)
    for path in paths {
        ctx.addPath(path)
        ctx.fillPath()
    }
    ctx.endTransparencyLayer()
}

func drawIcon(in ctx: CGContext) {
    let body = CGRect(x: 100, y: 100, width: 824, height: 824)
    let shape = squircle(in: body)

    // Drop shadow under the icon body, as on macOS app icons.
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 28, color: color(0x000000, alpha: 0.30))
    ctx.addPath(shape)
    ctx.setFillColor(color(0x2F5BFF))
    ctx.fillPath()
    ctx.restoreGState()

    // Background gradient.
    ctx.saveGState()
    ctx.addPath(shape)
    ctx.clip()
    let background = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
        colors: [color(0x5CC8FF), color(0x3B6CFF), color(0x5B3DF0)] as CFArray,
        locations: [0, 0.55, 1]
    )!
    ctx.drawLinearGradient(
        background, start: CGPoint(x: 230, y: 924), end: CGPoint(x: 800, y: 100), options: [])

    // A soft light from the top for depth.
    let glow = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
        colors: [color(0xFFFFFF, alpha: 0.28), color(0xFFFFFF, alpha: 0)] as CFArray,
        locations: [0, 1]
    )!
    ctx.drawRadialGradient(
        glow, startCenter: CGPoint(x: 430, y: 900), startRadius: 0,
        endCenter: CGPoint(x: 430, y: 900), endRadius: 620, options: [])
    ctx.restoreGState()

    // The mouse.
    let mouse = CGRect(x: 214, y: 272, width: 300, height: 480)
    let mousePath = CGPath(roundedRect: mouse, cornerWidth: 150, cornerHeight: 150, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -18), blur: 40, color: color(0x1A1F6B, alpha: 0.35))
    ctx.addPath(mousePath)
    ctx.setFillColor(color(0xFFFFFF))
    ctx.fillPath()
    ctx.restoreGState()

    // Subtle shading on the mouse body.
    ctx.saveGState()
    ctx.addPath(mousePath)
    ctx.clip()
    let shade = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
        colors: [color(0xFFFFFF, alpha: 0), color(0xC9D6FF, alpha: 0.55)] as CFArray,
        locations: [0, 1]
    )!
    ctx.drawLinearGradient(
        shade, start: CGPoint(x: 0, y: mouse.maxY - 160), end: CGPoint(x: 0, y: mouse.minY), options: [])

    // The seam between the two buttons, ending at the wheel.
    let wheel = CGRect(x: mouse.midX - 23, y: mouse.maxY - 186, width: 46, height: 100)
    ctx.setStrokeColor(color(0xB8C6F5))
    ctx.setLineWidth(9)
    ctx.move(to: CGPoint(x: mouse.midX, y: mouse.maxY + 20))
    ctx.addLine(to: CGPoint(x: mouse.midX, y: wheel.midY))
    ctx.strokePath()
    ctx.restoreGState()

    // The scroll wheel.
    let wheelPath = CGPath(roundedRect: wheel, cornerWidth: 24, cornerHeight: 24, transform: nil)
    ctx.saveGState()
    ctx.addPath(wheelPath)
    ctx.clip()
    let wheelGradient = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
        colors: [color(0x4F8BFF), color(0x4A3FE0)] as CFArray,
        locations: [0, 1]
    )!
    ctx.drawLinearGradient(
        wheelGradient, start: CGPoint(x: 0, y: wheel.maxY), end: CGPoint(x: 0, y: wheel.minY), options: [])
    ctx.restoreGState()

    // Two arrows: up (the trackpad's natural direction) and down (the mouse wheel's).
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -8), blur: 20, color: color(0x1A1F6B, alpha: 0.30))
    fill(
        arrow(centerX: 636, tailY: 470, tipY: 742, shaftWidth: 42, headWidth: 120), in: ctx,
        color: color(0xFFFFFF))
    ctx.setAlpha(0.6)
    fill(
        arrow(centerX: 756, tailY: 554, tipY: 282, shaftWidth: 42, headWidth: 120), in: ctx,
        color: color(0xFFFFFF))
    ctx.restoreGState()

    // A thin highlight along the rim.
    ctx.saveGState()
    ctx.addPath(squircle(in: body.insetBy(dx: 1.5, dy: 1.5)))
    ctx.setStrokeColor(color(0xFFFFFF, alpha: 0.22))
    ctx.setLineWidth(3)
    ctx.strokePath()
    ctx.restoreGState()
}

func renderMaster() -> CGImage {
    let ctx = CGContext(
        data: nil, width: Int(canvas), height: Int(canvas), bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high
    drawIcon(in: ctx)
    return ctx.makeImage()!
}

func resized(_ image: CGImage, to size: Int) -> CGImage {
    let ctx = CGContext(
        data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.interpolationQuality = .high
    ctx.draw(image, in: CGRect(x: 0, y: 0, width: size, height: size))
    return ctx.makeImage()!
}

func writePNG(_ image: CGImage, to url: URL) throws {
    let rep = NSBitmapImageRep(cgImage: image)
    guard let data = rep.representation(using: .png, properties: [:]) else {
        throw CocoaError(.fileWriteUnknown)
    }
    try data.write(to: url)
}

let arguments = CommandLine.arguments.dropFirst()
guard let icnsPath = arguments.first else {
    FileHandle.standardError.write(Data("usage: make-icon.swift <AppIcon.icns> [preview.png]\n".utf8))
    exit(64)
}

let master = renderMaster()
let fileManager = FileManager.default
let iconset = fileManager.temporaryDirectory
    .appendingPathComponent("ScrollFix-\(UUID().uuidString).iconset", isDirectory: true)
try fileManager.createDirectory(at: iconset, withIntermediateDirectories: true)
defer { try? fileManager.removeItem(at: iconset) }

for points in [16, 32, 128, 256, 512] {
    try writePNG(resized(master, to: points), to: iconset.appendingPathComponent("icon_\(points)x\(points).png"))
    try writePNG(
        resized(master, to: points * 2), to: iconset.appendingPathComponent("icon_\(points)x\(points)@2x.png"))
}

let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["--convert", "icns", "--output", icnsPath, iconset.path]
try iconutil.run()
iconutil.waitUntilExit()
guard iconutil.terminationStatus == 0 else { exit(iconutil.terminationStatus) }
print("Wrote \(icnsPath)")

if let previewPath = arguments.dropFirst().first {
    try writePNG(master, to: URL(fileURLWithPath: previewPath))
    print("Wrote \(previewPath)")
}
