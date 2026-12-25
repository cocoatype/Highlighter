//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import EditingEngine
import Logging
import Redactions

extension EditorCanvasView {
    func strokeDidEnd(_ strokePath: RedactionPath) {
        switch highlighterTool {
        case .manual:
            redactManually(along: strokePath)
        case .magic, .lasso:
            break // added in #616
        case .eraser:
            erase(along: strokePath)
        }

        let telemetry = StrokeTelemetryEventFactory()
        logger.log(telemetry.event(tool: highlighterTool, rgb: color))
        ActivationRecorder().record(telemetry.firstStrokeMilestone(tool: highlighterTool))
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
