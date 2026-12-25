//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Testing
import UIKit

import FactoryKit
import FactoryTesting

import EditingEngine
import Geometry
import Redactions

@testable import Editing

@MainActor
@Suite(.container)
struct PhotoEditingWorkspaceViewEraserTests {
    @Test func eraserRemovesOnlyTouchedRedactions() throws {
        Container.shared.eraserIntersectionFinder.register { StubIntersectionFinder() }
        let touched = redaction(x: 100)
        let untouched = redaction(x: 300)
        let workspaceView = PhotoEditingWorkspaceView()
        workspaceView.add([touched, untouched])
        workspaceView.highlighterTool = .eraser

        let strokeView = try #require(workspaceView.subviews.compactMap { $0 as? PhotoEditingPathBrushStrokeView }.first)
        strokeView.touchesBegan([StubTouch(location: CGPoint(x: 110, y: 50))], with: nil)
        strokeView.touchesMoved([StubTouch(location: CGPoint(x: 110, y: 250))], with: nil)
        workspaceView.handleStrokeCompletion()

        #expect(workspaceView.redactions == [untouched])
    }

    private func redaction(x: Double) -> Redaction {
        Redaction(color: .black, parts: [
            .shape(Shape(
                bottomLeft: CGPoint(x: x, y: 120),
                bottomRight: CGPoint(x: x + 20, y: 120),
                topLeft: CGPoint(x: x, y: 100),
                topRight: CGPoint(x: x + 20, y: 100)
            )),
        ])
    }
}

private struct StubIntersectionFinder: IntersectionFinder {
    func intersectionExists(between lhs: CGPath, and rhs: CGPath) -> Bool {
        lhs.boundingBoxOfPath.intersects(rhs.boundingBoxOfPath)
    }
}

private class StubTouch: UITouch {
    private let location: CGPoint

    init(location: CGPoint) {
        self.location = location
        super.init()
    }

    override func location(in view: UIView?) -> CGPoint { location }
}
