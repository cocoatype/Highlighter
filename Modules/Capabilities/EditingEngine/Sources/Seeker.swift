//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation

import FactoryKit

import Logging
import Observations

/// Runs Seek and Destroy on a canvas: previewing the matches for a search as it's typed, then redacting them.
///
/// This doesn't know how the search is presented. The presenter calls it as the user types, finishes, and cancels.
@MainActor
public final class Seeker {
    public init(canvas: any SeekCanvas) {
        self.canvas = canvas
    }

    /// Starts a search. Call this when the search is presented.
    public func start() {
        guard isSeeking == false else { return }
        isSeeking = true
        logger.log(Event(name: "PhotoEditingViewController.startSeeking"))
    }

    /// Previews the text that matches a search, replacing any existing preview.
    public func seek(_ text: String) {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        canvas.seekPreviewObservations = canvas.redactableCharacterObservations.matching(query)
    }

    /// Redacts the previewed matches, then clears the preview.
    ///
    /// - Returns: Whether there was anything to redact.
    public func finish() -> Bool {
        let matches = canvas.seekPreviewObservations

        // named for the view controller that first logged this event; changing it would split the existing data
        logger.log(Event(
            name: "PhotoEditingViewController.finishSeeking",
            info: ["matchCount": String(matches.count)]
        ))

        canvas.redact(matches, joinSiblings: false)
        isSeeking = false
        cancel()

        return matches.isEmpty == false
    }

    /// Clears the preview without redacting anything. Safe to call when there's no search in progress.
    public func cancel() {
        if isSeeking {
            isSeeking = false
            logger.log(Event(name: "PhotoEditingViewController.cancelSeeking"))
        }

        canvas.seekPreviewObservations = []
    }

    // MARK: Boilerplate

    @Injected(\.logger) private var logger
    private let canvas: any SeekCanvas
    private var isSeeking = false
}
