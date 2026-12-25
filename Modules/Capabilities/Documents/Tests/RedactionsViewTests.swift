//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit

import DesignSystem
import EditingEngine
import Geometry
import Redactions
import Rendering

@testable import Documents

@MainActor
struct RedactionsViewTests {
    private static let size = CGSize(width: 200, height: 100)

    @Test(arguments: [shape, rotatedShape, path, shapeAndPath])
    func drawsRedactionsAsTheyAreExported(redaction: Redaction) async throws {
        let list = RedactionList()
        let canvas = EditorCanvasView(image: nil, pixelSize: Self.size, redactionList: list)
        // the canvas's layers are only connected to each other in a window
        let window = NSWindow(
            contentRect: CGRect(origin: .zero, size: Self.size),
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        canvas.wantsLayer = true
        window.contentView = canvas
        list.add(redaction)
        window.displayIfNeeded()
        CATransaction.flush()

        let displayed = try Self.bitmap { context in
            context.setFillColor(.white)
            context.fill(CGRect(origin: .zero, size: Self.size))
            try #require(canvas.layer).render(in: context)
        }
        let blank = try Self.bitmap { context in
            context.setFillColor(.white)
            context.fill(CGRect(origin: .zero, size: Self.size))
        }
        let exported = try await Container.shared.renderer()
            .render(image: #require(blank.makeImage()), orientation: .up, scale: 1, redactions: [redaction])
        let expected = try Self.bitmap { $0.draw(exported, in: CGRect(origin: .zero, size: Self.size)) }

        #expect(try Self.largestDifference(displayed, expected) <= 2)
        #expect(try Self.largestDifference(displayed, blank) == 255)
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

    nonisolated private static let path: Redaction = {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 60, y: 30))
        path.addLine(to: CGPoint(x: 140, y: 30))
        path.addLine(to: CGPoint(x: 140, y: 70))
        return Redaction(rgb: rgb, parts: [
            .path(RedactionPath(
                cgPath: path,
                lineWidth: 10,
                lineCapStyle: .butt,
                lineJoinStyle: .bevel,
                miterLimit: 10,
                flatness: 0.6,
                usesEvenOddFillRule: true
            )),
        ])
    }()

    nonisolated private static let shapeAndPath = Redaction(rgb: rgb, parts: shape.parts + path.parts)

    private static func bitmap(draw: (CGContext) throws -> Void) throws -> CGContext {
        let context = try #require(CGContext(
            data: nil,
            width: Int(size.width),
            height: Int(size.height),
            bitsPerComponent: 8,
            bytesPerRow: Int(size.width) * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ))
        try draw(context)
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
