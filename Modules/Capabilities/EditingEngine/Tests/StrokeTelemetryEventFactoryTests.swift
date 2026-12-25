//  Created by Geoff Pado on 12/5/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import Testing

import DesignSystem
import Tools

@testable import EditingEngine
@testable import Logging

struct StrokeTelemetryEventFactoryTests {
    @Test(arguments: [
        (HighlighterTool.magic, 0x000000, String?.some("#000000")),
        (.magic, 0xFF0000, "#ff0000"),
        (.lasso, 0x000000, "#000000"),
        (.lasso, 0xFF0000, "#ff0000"),
        (.manual, 0x000000, "#000000"),
        (.manual, 0x336699, "#336699"),
        (.eraser, 0x000000, nil),
        (.eraser, 0xFF0000, nil),
    ])
    func check(tool: HighlighterTool, inputHex: Int, outputColor: String?) {
        let event = StrokeTelemetryEventFactory().event(
            tool: tool,
            rgb: RGB(hex: inputHex)
        )
        #expect(event.name == "PhotoEditingWorkspaceView.strokeCompleted")
        switch tool {
        case .magic:
            #expect(event.info["tool"] == "magic")
        case .lasso:
            #expect(event.info["tool"] == "lasso")
        case .manual:
            #expect(event.info["tool"] == "manual")
        case .eraser:
            #expect(event.info["tool"] == "eraser")
        }

        #expect(event.info["color"] == outputColor)
    }
}
