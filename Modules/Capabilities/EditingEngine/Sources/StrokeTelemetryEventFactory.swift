//  Created by Geoff Pado on 12/5/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import DesignSystem
import Logging
import Tools

/// Makes the event and milestone that are logged when a stroke is completed.
public struct StrokeTelemetryEventFactory: Sendable {
    // named for the view that first logged this event; changing it would split the existing data
    private static let eventName = Event.Name("PhotoEditingWorkspaceView.strokeCompleted")
    private static let toolKey = "tool"
    private static let colorKey = "color"

    public init() {}

    public func event(tool: HighlighterTool, rgb: RGB) -> Event {
        var info = [Self.toolKey: value(for: tool)]
        if tool.logsColor {
            info[Self.colorKey] = rgb.hexString
        }

        return Event(name: Self.eventName, info: info)
    }

    public func firstStrokeMilestone(tool: HighlighterTool) -> ActivationMilestone {
        .firstStroke(tool: value(for: tool))
    }

    private func value(for tool: HighlighterTool) -> String {
        switch tool {
        case .magic: "magic"
        case .lasso: "lasso"
        case .manual: "manual"
        case .eraser: "eraser"
        }
    }
}

fileprivate extension HighlighterTool {
    var logsColor: Bool {
        switch self {
        case .magic, .lasso, .manual: true
        case .eraser: false
        }
    }
}
