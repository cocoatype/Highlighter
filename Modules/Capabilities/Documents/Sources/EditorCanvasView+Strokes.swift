//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import CoreGraphics

import EditingEngine
import Geometry
import Logging
import Observations
import Redactions

extension EditorCanvasView {
    func strokeDidEnd(_ strokePath: RedactionPath) {
        switch highlighterTool {
        case .manual:
            redactManually(along: strokePath)
        case .magic, .lasso:
            redactText(coveredBy: strokePath)
        case .eraser:
            erase(along: strokePath)
        }

        let telemetry = StrokeTelemetryEventFactory()
        logger.log(telemetry.event(tool: highlighterTool, rgb: color))
        ActivationRecorder().record(telemetry.firstStrokeMilestone(tool: highlighterTool))
    }

    private func redactText(coveredBy strokePath: RedactionPath) {
        if highlighterTool == .magic, let clickLocation = clickLocation(of: strokePath) {
            return redactText(at: clickLocation)
        }

        guard let redaction = StrokeRedactionGenerator(tool: highlighterTool, rgb: color)
            .redaction(for: strokePath, characterObservations: redactableCharacterObservations)
        else { return }
        redactionList.add(redaction)
    }

    // This is deliberately different from Catalyst, where a click that doesn't move redacts nothing. It's here rather
    // than in `StrokeRedactionGenerator` so that the other apps don't change.
    private func redactText(at location: CGPoint) {
        let clickedObservations = redactableCharacterObservations.filter { $0.path.contains(location) }
        // the second click of a double-click would otherwise add the same redaction again
        guard let redaction = Redaction(clickedObservations, rgb: color),
              redactionList.redactions.contains(redaction) == false
        else { return }
        redactionList.add(redaction)
    }

    /// Where a click was, or `nil` if the stroke is a drag. The mouse can move slightly during a click.
    private func clickLocation(of strokePath: RedactionPath) -> CGPoint? {
        let bounds = strokePath.cgPath.boundingBoxOfPath
        // strokes are 10 points wide on screen at any scale, so this is always 3 points
        let clickSize = strokePath.lineWidth * 0.3
        guard bounds.width <= clickSize, bounds.height <= clickSize else { return nil }
        return bounds.center
    }

    private func redactManually(along strokePath: RedactionPath) {
        // a click without a drag has no length, so its redaction would be invisible (#745)
        guard strokePath.cgPath.boundingBoxOfPath.size != .zero,
              let redaction = StrokeRedactionGenerator(tool: .manual, rgb: color)
                  .redaction(for: strokePath, characterObservations: [])
        else { return }

        redactionList.add(redaction)
    }

    private func erase(along strokePath: RedactionPath) {
        redactionList.remove(EraserHitTester().redactions(in: redactionList.redactions, touchedBy: strokePath))
    }
}
#endif
