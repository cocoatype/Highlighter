//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import EditingEngine
import Geometry

@testable import Documents

@MainActor
struct CanvasScrollViewTests {
    // MARK: Fitting

    @Test(arguments: [
        (NSSize(width: 200, height: 100), 0.5),
        (NSSize(width: 800, height: 400), 2),
        // there's space around the image
        (NSSize(width: 200, height: 300), 0.5),
        (NSSize(width: 600, height: 100), 0.5),
    ] as [(NSSize, CGFloat)])
    func startsZoomedToFitAndCentered(windowSize: NSSize, expectedMagnification: CGFloat) {
        let (scrollView, canvas) = Self.scrollView(windowSize: windowSize)

        #expect(scrollView.magnification == expectedMagnification)
        let frame = scrollView.convert(canvas.bounds, from: canvas)
        #expect(frame.isClose(to: CGRect(origin: .zero, size: Self.imageSize).fitting(rect: scrollView.bounds)))
        #expect(scrollView.canZoomIn)
        #expect(scrollView.canZoomOut == false)
    }

    @Test func staysFittedAsTheWindowResizes() {
        let (scrollView, _) = Self.scrollView(windowSize: NSSize(width: 200, height: 100))

        scrollView.resize(to: NSSize(width: 300, height: 300))
        #expect(scrollView.magnification == 0.75)

        scrollView.resize(to: NSSize(width: 100, height: 300))
        #expect(scrollView.magnification == 0.25)
    }

    @Test func staysZoomedInAsTheWindowResizesUnlessItWouldBeTooSmall() {
        let (scrollView, _) = Self.scrollView(windowSize: NSSize(width: 200, height: 100))
        scrollView.zoomIn()

        scrollView.resize(to: NSSize(width: 100, height: 50))
        #expect(scrollView.magnification == 0.75)
        #expect(scrollView.canZoomOut)

        scrollView.resize(to: NSSize(width: 800, height: 400))
        #expect(scrollView.magnification == 2)
        #expect(scrollView.canZoomOut == false)
    }

    @Test func tinyImagesStopGrowingAtTheLastStop() {
        let canvas = NSView()
        let scrollView = CanvasScrollView(canvasView: canvas, canvasSize: CGSize(width: 16, height: 16))

        for (length, expectedMagnification) in [(160, 10), (600, 30), (1000, 30), (320, 20), (16, 1)] as [(CGFloat, CGFloat)] {
            scrollView.resize(to: NSSize(width: length, height: length))

            #expect(scrollView.magnification == expectedMagnification)
            #expect(scrollView.canZoomOut == false)
            let frame = scrollView.convert(canvas.bounds, from: canvas)
            #expect(abs(frame.midX - length / 2) < 1)
            #expect(abs(frame.midY - length / 2) < 1)
        }
    }

    // MARK: Scrollers

    @Test(arguments: [NSScroller.Style.legacy, .overlay])
    func scrollersOnlyAppearWhenZoomedIn(style: NSScroller.Style) {
        // legacy scrollers take up space
        let windowSizes = stride(from: 200, to: 1100, by: 37).flatMap { width in
            stride(from: 150, to: 900, by: 53).map { NSSize(width: width, height: $0) }
        }
        let canvas = NSView()
        let scrollView = CanvasScrollView(canvasView: canvas, canvasSize: CGSize(width: 333, height: 243.423))
        scrollView.scrollerStyle = style

        for windowSize in windowSizes {
            scrollView.resize(to: windowSize)
            #expect(scrollView.contentView.frame == scrollView.bounds)
            #expect(scrollView.hasVerticalScroller == false)
            #expect(scrollView.hasHorizontalScroller == false)

            scrollView.magnification = 20
            #expect(scrollView.verticalScroller?.isHidden == false)
            #expect(scrollView.horizontalScroller?.isHidden == false)

            scrollView.zoomToFit()
            #expect(scrollView.contentView.frame == scrollView.bounds)
            let frame = scrollView.convert(canvas.bounds, from: canvas)
            #expect(abs(frame.midX - windowSize.width / 2) < 1)
            #expect(abs(frame.midY - windowSize.height / 2) < 1)
        }
    }

    // MARK: Stops

    @Test func zoomsThroughTheStops() {
        // the image fits at 0.35, between two stops
        let (scrollView, _) = Self.scrollView(windowSize: NSSize(width: 140, height: 70))
        let fittedMagnification = scrollView.magnification

        scrollView.zoomIn()
        #expect(scrollView.magnification == 0.4)
        scrollView.zoomIn()
        #expect(scrollView.magnification == 0.5)
        scrollView.zoomOut()
        #expect(scrollView.magnification == 0.4)
        scrollView.zoomOut()
        #expect(scrollView.magnification == fittedMagnification)
        #expect(scrollView.canZoomOut == false)
    }

    @Test func stopsZoomingInAtTheLastStop() {
        let (scrollView, _) = Self.scrollView(windowSize: NSSize(width: 200, height: 100))

        scrollView.magnification = 29
        #expect(scrollView.canZoomIn)
        scrollView.zoomIn()

        #expect(scrollView.magnification == 30)
        #expect(scrollView.canZoomIn == false)
    }

    @Test func zoomToFitShowsTheWholeImage() {
        let (scrollView, canvas) = Self.scrollView(windowSize: NSSize(width: 200, height: 100))
        scrollView.magnification = 7

        scrollView.zoomToFit()

        #expect(scrollView.magnification == 0.5)
        #expect(scrollView.convert(canvas.bounds, from: canvas).isClose(to: scrollView.bounds))
    }

    // MARK: Overlay

    @Test(arguments: [
        CGSize(width: 400, height: 200),
        // displayed at half its width or height, because of its resolution
        CGSize(width: 200, height: 200),
        CGSize(width: 400, height: 100),
    ], [0.1, 1, 3] as [CGFloat])
    func overlayStaysAlignedWithTheImage(imageSize: CGSize, magnification: CGFloat) {
        let canvas = EditorCanvasView(image: NSImage(size: imageSize), pixelSize: Self.imageSize, redactionList: RedactionList())
        let scrollView = CanvasScrollView(
            canvasView: canvas,
            canvasSize: CanvasScrollView.canvasSize(imageSize: imageSize, pixelSize: Self.imageSize)
        )
        scrollView.resize(to: NSSize(width: 20, height: 20))
        scrollView.magnification = magnification
        scrollView.layoutSubtreeIfNeeded()

        let imageFrame = scrollView.convert(canvas.bounds, from: canvas)
        let topLeftQuarter = canvas.textOverlayView.convert(CGRect(x: 0, y: 0, width: 200, height: 100), to: scrollView)

        #expect(abs(imageFrame.width / imageFrame.height - imageSize.width / imageSize.height) < 0.001)
        // the scroll view is flipped
        let expectedRect = CGRect(x: imageFrame.minX, y: imageFrame.minY, width: imageFrame.width / 2, height: imageFrame.height / 2)
        #expect(topLeftQuarter.isClose(to: expectedRect))
    }

    @Test func canvasKeepsTheResolutionOfTheSharperDimension() {
        let size = CanvasScrollView.canvasSize(imageSize: CGSize(width: 200, height: 200), pixelSize: Self.imageSize)

        #expect(size == CGSize(width: 400, height: 400))
    }

    // MARK: Helpers

    private static let imageSize = CGSize(width: 400, height: 200)

    private static func scrollView(windowSize: NSSize) -> (CanvasScrollView, EditorCanvasView) {
        let canvas = EditorCanvasView(image: NSImage(size: imageSize), pixelSize: imageSize, redactionList: RedactionList())
        let scrollView = CanvasScrollView(canvasView: canvas, canvasSize: imageSize)
        scrollView.resize(to: windowSize)
        return (scrollView, canvas)
    }
}

private extension NSView {
    func resize(to size: NSSize) {
        setFrameSize(size)
        layoutSubtreeIfNeeded()
    }
}

private extension CGRect {
    func isClose(to other: CGRect) -> Bool {
        [(minX, other.minX), (minY, other.minY), (width, other.width), (height, other.height)]
            .allSatisfy { abs($0 - $1) < 1 }
    }
}
#endif
