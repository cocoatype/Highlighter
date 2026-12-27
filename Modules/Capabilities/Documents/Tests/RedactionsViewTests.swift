//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import Brushes
import DesignSystem
import EditingEngine
import Geometry
import Redactions
import Rendering

@testable import Documents

@MainActor
@Suite(.container)
struct RedactionsViewTests {
    private static let size = CGSize(width: 200, height: 100)

    @Test(arguments: [shape, rotatedShape, path, shapeAndPath])
    func drawsRedactionsAsTheyAreExported(redaction: Redaction) async throws {
        let displayed = try Self.displayedImage(of: redaction, canvasSize: Self.size)
        let blank = try Self.bitmap(size: Self.size) { _ in }
        let exported = try await Container.shared.renderer()
            .render(image: #require(blank.makeImage()), orientation: .up, scale: 1, redactions: [redaction])
        let expected = try Self.bitmap(size: Self.size) { $0.draw(exported, in: CGRect(origin: .zero, size: Self.size)) }

        #expect(try Self.largestDifference(displayed, expected) <= 2)
        // only checks that something was drawn, because brush stamps depend on the screen's scale (#744)
        #expect(try Self.largestDifference(displayed, blank) > 200)
    }

    @Test(arguments: [1, 2, 3] as [CGFloat])
    func thinStrokesAreOpaque(brushScale: CGFloat) async throws {
        Container.shared.brushScale.register { brushScale }

        let displayed = try Self.displayedImage(of: Self.thinPath, canvasSize: Self.size)
        let blank = try Self.bitmap(size: Self.size) { _ in }
        let exported = try await Container.shared.renderer()
            .render(image: #require(blank.makeImage()), orientation: .up, scale: 1, redactions: [Self.thinPath])

        for image in try [#require(displayed.makeImage()), exported] {
            let bitmap = NSBitmapImageRep(cgImage: image)
            // the background is white, so any green is from what's underneath
            #expect((70..<130).allSatisfy { bitmap.colorAt(x: $0, y: 30)?.greenComponent == 0 })
            #expect((40..<60).allSatisfy { bitmap.colorAt(x: 140, y: $0)?.greenComponent == 0 })
        }
    }

    // The canvas shows the 200 by 100 image at half size, double size, and at its own size with space around it.
    @Test(arguments: [
        (CGSize(width: 100, height: 50), CGRect(x: 0, y: 0, width: 100, height: 50)),
        (CGSize(width: 400, height: 200), CGRect(x: 0, y: 0, width: 400, height: 200)),
        (CGSize(width: 200, height: 300), CGRect(x: 0, y: 100, width: 200, height: 100)),
        (CGSize(width: 300, height: 100), CGRect(x: 50, y: 0, width: 200, height: 100)),
    ])
    func redactionsStayOverTheSamePartOfTheImage(canvasSize: CGSize, imageFrame: CGRect) throws {
        let displayed = try Self.displayedImage(of: Self.shape, canvasSize: canvasSize)
        let bitmap = try NSBitmapImageRep(cgImage: #require(displayed.makeImage()))

        /// Whether the redaction covers a point in the image.
        func isRedacted(x: CGFloat, y: CGFloat) -> Bool {
            let scale = imageFrame.width / Self.size.width
            let color = bitmap.colorAt(x: Int(imageFrame.minX + x * scale), y: Int(imageFrame.minY + y * scale))
            return (color?.greenComponent ?? 1) < 0.1
        }

        // the shape covers (40, 20) to (120, 40)
        #expect(isRedacted(x: 80, y: 30))
        #expect(isRedacted(x: 44, y: 24))
        #expect(isRedacted(x: 116, y: 36))
        #expect(isRedacted(x: 30, y: 30) == false)
        #expect(isRedacted(x: 130, y: 30) == false)
        #expect(isRedacted(x: 80, y: 14) == false)
        #expect(isRedacted(x: 80, y: 46) == false)
        // the same distance from the bottom, to check that it isn't upside down
        #expect(isRedacted(x: 80, y: 70) == false)
    }

    @Test func followsChangesToTheList() throws {
        let list = RedactionList()
        list.add(Self.shape)
        let view = RedactionsView(redactionList: list)
        #expect(view.layer?.sublayers?.count == 1)

        list.add(Self.shapeAndPath)
        #expect(view.layer?.sublayers?.count == 3)

        list.removeAllRedactions()
        #expect(view.layer?.sublayers?.isEmpty != false)
    }

    // MARK: Helpers

    nonisolated private static let rgb = RGB(hex: 0xFF00FF)

    nonisolated private static let shape = Redaction(rgb: rgb, parts: [
        .shape(Shape(
            bottomLeft: CGPoint(x: 40, y: 40),
            bottomRight: CGPoint(x: 120, y: 40),
            topLeft: CGPoint(x: 40, y: 20),
            topRight: CGPoint(x: 120, y: 20)
        )),
    ])

    nonisolated private static let rotatedShape = Redaction(rgb: rgb, parts: [
        .shape(Shape(
            bottomLeft: CGPoint(x: 40, y: 50),
            bottomRight: CGPoint(x: 120, y: 80),
            topLeft: CGPoint(x: 46, y: 34),
            topRight: CGPoint(x: 126, y: 64)
        )),
    ])

    nonisolated private static let path = pathRedaction(lineWidth: 10)
    nonisolated private static let thinPath = pathRedaction(lineWidth: 4)

    nonisolated private static func pathRedaction(lineWidth: CGFloat) -> Redaction {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 60, y: 30))
        path.addLine(to: CGPoint(x: 140, y: 30))
        path.addLine(to: CGPoint(x: 140, y: 70))
        return Redaction(rgb: rgb, parts: [
            .path(RedactionPath(
                cgPath: path,
                lineWidth: lineWidth,
                lineCapStyle: .butt,
                lineJoinStyle: .bevel,
                miterLimit: 10,
                flatness: 0.6,
                usesEvenOddFillRule: true
            )),
        ])
    }

    nonisolated private static let shapeAndPath = Redaction(rgb: rgb, parts: shape.parts + path.parts)

    /// What a canvas shows for a redaction, on a white background.
    private static func displayedImage(of redaction: Redaction, canvasSize: CGSize) throws -> CGContext {
        let list = RedactionList()
        let canvas = EditorCanvasView(image: NSImage(size: size), pixelSize: size, redactionList: list)
        // the canvas's layers are only connected to each other in a window
        let window = NSWindow(
            contentRect: CGRect(origin: .zero, size: canvasSize),
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        canvas.wantsLayer = true
        window.contentView = canvas
        list.add(redaction)
        window.displayIfNeeded()
        CATransaction.flush()

        let layer = try #require(canvas.layer)
        return try bitmap(size: canvasSize) { layer.render(in: $0) }
    }

    /// Draws on a white background.
    private static func bitmap(size: CGSize, draw: (CGContext) -> Void) throws -> CGContext {
        let context = try #require(CGContext(
            data: nil,
            width: Int(size.width),
            height: Int(size.height),
            bitsPerComponent: 8,
            bytesPerRow: Int(size.width) * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ))
        context.setFillColor(.white)
        context.fill(CGRect(origin: .zero, size: size))
        draw(context)
        return context
    }

    /// The largest difference between any component of the same pixel in two bitmaps.
    private static func largestDifference(_ lhs: CGContext, _ rhs: CGContext) throws -> Int {
        let count = lhs.bytesPerRow * lhs.height
        let lhsBytes = try UnsafeRawBufferPointer(start: #require(lhs.data), count: count)
        let rhsBytes = try UnsafeRawBufferPointer(start: #require(rhs.data), count: count)
        return zip(lhsBytes, rhsBytes).map { abs(Int($0) - Int($1)) }.max() ?? 0
    }
}
#endif
