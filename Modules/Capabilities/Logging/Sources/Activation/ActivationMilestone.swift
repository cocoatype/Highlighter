//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Defaults

/// Something worth knowing whether, and how soon, a new install does for the first time.
public enum ActivationMilestone: Sendable {
    case firstEditorOpen(reason: EditorPresentationReason)
    case firstStroke(tool: String)
    case firstExport(style: ExportStyle)

    /// Whether this milestone has already been reached on this install.
    var key: Key<Bool> {
        switch self {
        case .firstEditorOpen: Keys.hasReachedFirstEditorOpen
        case .firstStroke: Keys.hasReachedFirstStroke
        case .firstExport: Keys.hasReachedFirstExport
        }
    }

    var event: Event {
        let info = switch self {
        case .firstEditorOpen(let reason): ["milestone": "firstEditorOpen", "reason": reason.value]
        case .firstStroke(let tool): ["milestone": "firstStroke", "tool": tool]
        case .firstExport(let style): ["milestone": "firstExport", "style": style.value]
        }

        return Event(name: "Activation.milestoneReached", info: info)
    }
}
