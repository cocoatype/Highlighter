//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import FactoryKit

import EditingEngine
import ErrorHandling
import Redactions

/// Shows the redactions in a `RedactionList`.
///
/// The view's bounds need to be the size of the image in pixels, which is the space that redactions are in.
final class RedactionsView: NSView {
    init(redactionList: RedactionList) {
        self.redactionList = redactionList
        super.init(frame: .zero)
        wantsLayer = true
        clipsToBounds = true

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateLayers),
            name: RedactionList.redactionsDidChange,
            object: redactionList
        )
        updateLayers()
    }

    // redactions have their origin at the top left
    override var isFlipped: Bool { true }

    @objc private func updateLayers() {
        do {
            layer?.sublayers = try redactionList.redactions.flatMap { redaction in
                try redaction.parts.map { try RedactionPartLayer(part: $0, rgb: redaction.rgb) }
            }
        } catch {
            errorHandler.log(error, module: "Documents", type: "RedactionsView")
            layer?.sublayers = nil
        }
    }

    // MARK: Boilerplate

    @Injected(\.errorHandler) private var errorHandler
    private let redactionList: RedactionList

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
