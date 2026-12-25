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
            break // added in #617
        }

        let telemetry = StrokeTelemetryEventFactory()
        logger.log(telemetry.event(tool: highlighterTool, rgb: color))
        ActivationRecorder().record(telemetry.firstStrokeMilestone(tool: highlighterTool))
    }

    private func redactText(coveredBy strokePath: RedactionPath) {
        let redaction = if highlighterTool == .magic, let clickLocation = clickLocation(of: strokePath) {
            Redaction(redactableCharacterObservations.filter { $0.path.contains(clickLocation) }, rgb: color)
        } else {
            StrokeRedactionGenerator(tool: highlighterTool, rgb: color)
                .redaction(for: strokePath, characterObservations: redactableCharacterObservations)
        }

        guard let redaction else { return }
        redactionList.add(redaction)
    }

    /// Where a click was, or `nil` if the stroke is a drag. The mouse can move slightly during a click.
    private func clickLocation(of strokePath: RedactionPath) -> CGPoint? {
        let bounds = strokePath.cgPath.boundingBoxOfPath
        // strokes are always the same width on screen, so this is the same distance on screen at any scale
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
}
#endif
