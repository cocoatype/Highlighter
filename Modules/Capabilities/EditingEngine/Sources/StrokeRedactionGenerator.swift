//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics

import DesignSystem
import Geometry
import Observations
import Redactions
import Tools

/// Makes the redaction for a completed stroke of one of the highlighter tools.
public struct StrokeRedactionGenerator: Sendable {
    private let tool: HighlighterTool
    private let rgb: RGB

    public init(tool: HighlighterTool, rgb: RGB) {
        self.tool = tool
        self.rgb = rgb
    }

    /// The redaction for a stroke, or `nil` if the stroke doesn't redact anything. The eraser never does.
    ///
    /// - Parameter characterObservations: The text that the magic highlighter and the lasso can redact.
    public func redaction(
        for strokePath: RedactionPath,
        characterObservations: [CharacterObservation]
    ) -> Redaction? {
        switch tool {
        case .magic:
            let strokeBorderPath = strokePath.strokeBorderPath
            return Redaction(characterObservations.filter { strokeBorderPath.contains($0.bounds.center) }, rgb: rgb)
        case .lasso:
            // brewpsyDaisy by @AdamWulf on 2024-12-04
            // the path to lasso
            let brewpsyDaisy = strokePath.cgPath
            let fillRule: CGPathFillRule = strokePath.usesEvenOddFillRule ? .evenOdd : .winding

            // swiftGodotGoGo by @CompileDev on 2025-01-31
            // the observations to redact
            let swiftGodotGoGo = characterObservations
                .filter { brewpsyDaisy.contains($0.bounds.center, using: fillRule) }

            // reloag by @mono_nz on 2025-01-31
            // the new redaction containing the lasso'd observations
            let reloag = Redaction(swiftGodotGoGo, rgb: rgb)
            return reloag
        case .manual:
            return Redaction(rgb: rgb, parts: [.path(strokePath)])
        case .eraser:
            return nil
        }
    }
}
