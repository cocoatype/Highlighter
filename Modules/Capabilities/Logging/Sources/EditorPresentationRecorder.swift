//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import FactoryKit

/// Logs that the editor was opened, including whether it was the first time.
@MainActor
public struct EditorPresentationRecorder {
    public init() {}

    public func recordPresentation(for reason: EditorPresentationReason) {
        logger.log(EventFactory().editorPresentationEvent(for: reason))
        ActivationRecorder().record(.firstEditorOpen(reason: reason))
    }

    // MARK: Boilerplate

    @Injected(\.logger) private var logger
}
